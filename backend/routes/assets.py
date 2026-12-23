# routes/assets.py
import os
import uuid
from pathlib import Path
from fastapi import APIRouter, HTTPException, Depends, UploadFile, File
from sqlmodel import Session, select
from database import get_session
from models import Asset, AssetImage, Category
from auction_status import get_auction_status
from settle import settle_ended
from auth import get_current_user
from pydantic import BaseModel
from datetime import datetime, timezone

router = APIRouter()

UPLOAD_DIR = Path(__file__).parent.parent / "uploads"
UPLOAD_DIR.mkdir(exist_ok=True)
# Render sets RENDER_EXTERNAL_URL automatically
PUBLIC_URL = os.getenv("RENDER_EXTERNAL_URL", "http://localhost:3000")


def to_api(asset: Asset, session: Session):
    data = asset.model_dump()
    data["status"] = get_auction_status(asset.status, asset.start_time, asset.end_time)
    data["start_time"] = asset.start_time.replace(tzinfo=timezone.utc)
    data["end_time"] = asset.end_time.replace(tzinfo=timezone.utc)
    rows = session.exec(
        select(AssetImage)
        .where(AssetImage.asset_id == asset.asset_id)
        .order_by(AssetImage.is_primary.desc(), AssetImage.image_id)
    ).all()
    images = []
    for row in rows:
        item = row.model_dump()
        if item["file_path"].startswith("/"):
            item["file_path"] = PUBLIC_URL + item["file_path"]
        images.append(item)
    data["images"] = images
    data["image_url"] = images[0]["file_path"] if images else None
    return data


class AssetCreate(BaseModel):
    category_id: int
    title: str
    description: str = ""
    starting_price: float
    reserve_price: float
    min_increment: float
    start_time: datetime
    end_time: datetime
    images: list[str] = []


class AssetUpdate(BaseModel):
    title: str | None = None
    description: str | None = None
    end_time: datetime | None = None


@router.get("/")
def list_assets(
    category: str | None = None,
    search: str | None = None,
    status: str | None = None,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    settle_ended(session)
    q = select(Asset)
    if search:
        q = q.where(Asset.title.ilike(f"%{search}%"))
    if category:
        if category.isdigit():
            q = q.where(Asset.category_id == int(category))
        else:
            q = q.join(Category).where(Category.name.ilike(category))
    assets = [to_api(a, session) for a in session.exec(q).all()]
    if status:
        assets = [a for a in assets if a["status"] == status.lower()]
    return assets


@router.get("/mine")
def my_assets(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    settle_ended(session)
    if user["role"] not in ("seller", "both", "admin"):
        raise HTTPException(status_code=403, detail="Only sellers can view their listings")

    assets = session.exec(
        select(Asset).where(Asset.seller_id == user["id"])
    ).all()
    return [to_api(a, session) for a in assets]


@router.get("/{asset_id}")
def get_asset(
    asset_id: int,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    settle_ended(session)
    asset = session.get(Asset, asset_id)
    if not asset:
        raise HTTPException(status_code=404, detail="Asset not found")
    return to_api(asset, session)


@router.post("/", status_code=201)
def create_asset(
    body: AssetCreate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    # Iron Rule: admin cannot create assets
    if user["role"] == "admin":
        raise HTTPException(
            status_code=403,
            detail="Administrators cannot list assets. The admin oversees the platform.",
        )

    # Only sellers can create assets
    if user["role"] not in ("seller", "both", "admin"):
        raise HTTPException(status_code=403, detail="Only sellers can create assets")

    asset = Asset(
        seller_id=user["id"],
        category_id=body.category_id,
        title=body.title,
        description=body.description,
        starting_price=body.starting_price,
        reserve_price=body.reserve_price,
        min_increment=body.min_increment,
        current_price=body.starting_price,
        status="scheduled",
        start_time=body.start_time,
        end_time=body.end_time,
    )
    session.add(asset)
    session.commit()
    session.refresh(asset)

    return to_api(asset, session)


@router.put("/{asset_id}")
def update_asset(
    asset_id: int,
    body: AssetUpdate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] not in ("seller", "both", "admin"):
        raise HTTPException(status_code=403, detail="Only sellers can update assets")

    asset = session.get(Asset, asset_id)
    if not asset:
        raise HTTPException(status_code=404, detail="Asset not found")

    if user["role"] != "admin" and asset.seller_id != user["id"]:
        raise HTTPException(status_code=403, detail="You can only update your own assets")

    if body.title is not None:
        asset.title = body.title
    if body.description is not None:
        asset.description = body.description
    if body.end_time is not None:
        asset.end_time = body.end_time

    session.add(asset)
    session.commit()
    session.refresh(asset)
    return asset


@router.delete("/{asset_id}")
def delete_asset(
    asset_id: int,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] not in ("seller", "both", "admin"):
        raise HTTPException(status_code=403, detail="Only sellers can delete assets")

    asset = session.get(Asset, asset_id)
    if not asset:
        raise HTTPException(status_code=404, detail="Asset not found")

    if user["role"] != "admin" and asset.seller_id != user["id"]:
        raise HTTPException(status_code=403, detail="You can only delete your own assets")

    if to_api(asset, session)["status"] == "live":
        raise HTTPException(status_code=400, detail="Active assets cannot be deleted")

    session.delete(asset)
    session.commit()
    return {"message": "Asset deleted"}


def image_extension(data: bytes):
    if data.startswith(b"\xff\xd8\xff"):
        return "jpg"
    if data.startswith(b"\x89PNG"):
        return "png"
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "webp"
    return None


@router.post("/{asset_id}/images", status_code=201)
def upload_image(
    asset_id: int,
    file: UploadFile = File(...),
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    asset = session.get(Asset, asset_id)
    if not asset:
        raise HTTPException(status_code=404, detail="Asset not found")
    if asset.seller_id != user["id"]:
        raise HTTPException(status_code=403, detail="You can only add photos to your own assets")

    data = file.file.read(5 * 1024 * 1024 + 1)
    if len(data) > 5 * 1024 * 1024:
        raise HTTPException(status_code=400, detail="Each photo must be 5 MB or smaller")
    ext = image_extension(data)
    if not ext:
        raise HTTPException(status_code=400, detail="Only JPG, PNG or WEBP photos are allowed")

    name = f"{uuid.uuid4().hex}.{ext}"
    (UPLOAD_DIR / name).write_bytes(data)

    has_primary = session.exec(select(AssetImage).where(AssetImage.asset_id == asset_id)).first()
    image = AssetImage(asset_id=asset_id, file_path=f"/uploads/{name}", is_primary=has_primary is None)
    session.add(image)
    session.commit()
    return {"file_path": PUBLIC_URL + image.file_path}