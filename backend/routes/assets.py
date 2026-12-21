# routes/assets.py
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from database import get_session
from models import Asset, User
from auth import get_current_user
from pydantic import BaseModel
from datetime import datetime, timezone

router = APIRouter()


class AssetCreate(BaseModel):
    category_id: int
    title: str
    description: str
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
    q = select(Asset)
    if status:
        q = q.where(Asset.status == status)
    if search:
        q = q.where(Asset.title.ilike(f"%{search}%"))
    assets = session.exec(q).all()
    return assets


@router.get("/mine")
def my_assets(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] not in ("seller", "both", "admin"):
        raise HTTPException(status_code=403, detail="Only sellers can view their listings")

    assets = session.exec(
        select(Asset).where(Asset.seller_id == user["id"])
    ).all()
    return assets


@router.get("/{asset_id}")
def get_asset(
    asset_id: int,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    asset = session.get(Asset, asset_id)
    if not asset:
        raise HTTPException(status_code=404, detail="Asset not found")
    return asset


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
    return asset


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

    if asset.status == "active":
        raise HTTPException(status_code=400, detail="Active assets cannot be deleted")

    session.delete(asset)
    session.commit()
    return {"message": "Asset deleted"}