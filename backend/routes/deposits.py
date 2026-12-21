# routes/deposits.py
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from database import get_session
from models import Deposit
from auth import get_current_user
from pydantic import BaseModel
from datetime import datetime, timezone

router = APIRouter()


class DepositCreate(BaseModel):
    asset_id: int
    amount: float


@router.post("/")
def create_deposit(
    body: DepositCreate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] == "admin":
        raise HTTPException(status_code=403, detail="Administrators cannot place deposits")

    if user["role"] not in ("bidder", "both"):
        raise HTTPException(status_code=403, detail="Only bidders can place deposits")

    if body.amount <= 0:
        raise HTTPException(status_code=400, detail="amount must be positive")

    deposit = Deposit(
        user_id=user["id"],
        asset_id=body.asset_id,
        amount=body.amount,
        status="pending",
        created_at=datetime.now(timezone.utc),
    )
    session.add(deposit)
    session.commit()
    session.refresh(deposit)
    return deposit


@router.get("/me")
def my_deposits(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] not in ("bidder", "both"):
        raise HTTPException(status_code=403, detail="Only bidders have deposits")

    deposits = session.exec(
        select(Deposit)
        .where(Deposit.user_id == user["id"])
        .order_by(Deposit.created_at.desc())
    ).all()
    return deposits