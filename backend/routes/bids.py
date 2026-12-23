# routes/bids.py â€” atomic bid placement
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from sqlalchemy import text
from database import get_session
from models import Asset, Bid, User
from auth import get_current_user
from pydantic import BaseModel
from datetime import datetime, timezone

router = APIRouter()


class BidCreate(BaseModel):
    asset_id: int
    bid_amount: float


@router.post("/", status_code=201)
def place_bid(body: BidCreate, user: dict = Depends(get_current_user)):
    # Iron Rule: admin cannot bid
    if user["role"] == "admin":
        raise HTTPException(
            status_code=403,
            detail="Administrators cannot bid. The admin is a referee, not a player.",
        )

    # Only bidders can place bids (sellers cannot)
    if user["role"] not in ("bidder", "both"):
        raise HTTPException(
            status_code=403,
            detail="Only bidders can place bids",
        )

    if body.bid_amount <= 0:
        raise HTTPException(status_code=400, detail="bid_amount must be positive")

    from database import engine

    with engine.connect() as conn:
        # Email + KYC checks
        row = conn.execute(
            text(
                "SELECT email_verified, kyc_status FROM users WHERE user_id = :uid"
            ),
            {"uid": user["id"]},
        ).fetchone()

        if not row or not row[0]:
            raise HTTPException(status_code=403, detail="Please verify your email before bidding")

        if row[1] != "approved":
            raise HTTPException(status_code=403, detail="KYC must be approved before bidding")

        try:
            conn.execute(text("BEGIN IMMEDIATE"))

            asset_row = conn.execute(
                text(
                    "SELECT asset_id, seller_id, status, current_price, min_increment, start_time, end_time "
                    "FROM assets WHERE asset_id = :aid"
                ),
                {"aid": body.asset_id},
            ).fetchone()

            if not asset_row:
                conn.execute(text("ROLLBACK"))
                raise HTTPException(status_code=404, detail="Asset not found")

            asset_id, seller_id, status, current_price, min_increment, start_time, end_time = asset_row

            now = datetime.now(timezone.utc)

            # Anti-self-bidding
            if user["id"] == seller_id:
                conn.execute(text("ROLLBACK"))
                raise HTTPException(status_code=403, detail="You cannot bid on your own asset")

            if status == "scheduled":
                started = conn.execute(
                    text("SELECT :now >= :start"),
                    {"now": now, "start": start_time},
                ).scalar()
                if not started:
                    conn.execute(text("ROLLBACK"))
                    raise HTTPException(status_code=409, detail="Auction has not started yet")
                conn.execute(
                    text("UPDATE assets SET status = 'active' WHERE asset_id = :aid"),
                    {"aid": asset_id},
                )
            elif status != "active":
                conn.execute(text("ROLLBACK"))
                raise HTTPException(status_code=409, detail=f"Asset is {status}, cannot bid")

            # Auction ended?
            if end_time is not None:
                ended = conn.execute(
                    text("SELECT :now > :end"),
                    {"now": now, "end": end_time},
                ).scalar()
                if ended:
                    conn.execute(text("ROLLBACK"))
                    raise HTTPException(status_code=409, detail="Auction has ended")

            minimum_bid = current_price + min_increment
            if body.bid_amount < minimum_bid:
                conn.execute(text("ROLLBACK"))
                raise HTTPException(
                    status_code=400,
                    detail=f"Bid too low. Minimum is {minimum_bid}",
                )

            conn.execute(
                text(
                    "INSERT INTO bids (asset_id, user_id, bid_amount, placed_at) "
                    "VALUES (:aid, :uid, :amt, :now)"
                ),
                {
                    "aid": body.asset_id,
                    "uid": user["id"],
                    "amt": body.bid_amount,
                    "now": datetime.now(timezone.utc),
                },
            )
            conn.execute(
                text("UPDATE assets SET current_price = :amt WHERE asset_id = :aid"),
                {"amt": body.bid_amount, "aid": body.asset_id},
            )
            conn.execute(text("COMMIT"))

            return {"asset_id": body.asset_id, "bid_amount": body.bid_amount}
        except HTTPException:
            raise
        except Exception as e:
            try:
                conn.execute(text("ROLLBACK"))
            except Exception:
                pass
            if "locked" in str(e).lower():
                raise HTTPException(status_code=409, detail="Auction is busy, retry")
            raise HTTPException(status_code=500, detail=str(e))


@router.get("/users/me/bids")
def my_bids(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] not in ("bidder", "both"):
        raise HTTPException(status_code=403, detail="Only bidders have bid history")

    bids = session.exec(
        select(Bid).where(Bid.user_id == user["id"]).order_by(Bid.placed_at.desc())
    ).all()
    return bids


@router.get("/assets/{asset_id}/bids")
def asset_bids(
    asset_id: int,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    bids = session.exec(
        select(Bid).where(Bid.asset_id == asset_id).order_by(Bid.bid_amount.desc())
    ).all()
    return bids