# routes/auth.py
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from database import get_session
from models import User, RegisterRequest, LoginRequest
from auth import hash_password, verify_password, create_access_token, get_current_user
from datetime import datetime, timezone
from pydantic import BaseModel, Field
from typing import Optional

router = APIRouter()


class ProfileUpdateRequest(BaseModel):
    full_name: Optional[str] = None
    username: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None


class PasswordChangeRequest(BaseModel):
    current_password: str = Field(min_length=8)
    new_password: str = Field(min_length=8)


@router.post("/register", status_code=201)
def register(body: RegisterRequest, session: Session = Depends(get_session)):
    existing = session.exec(
        select(User).where((User.username == body.username) | (User.email == body.email))
    ).first()
    if existing:
        raise HTTPException(status_code=400, detail="Username or email already exists")

    new_user = User(
        username=body.username,
        email=body.email,
        password_hash=hash_password(body.password),
        full_name=body.full_name,
        phone=body.phone,
        role="user",
        kyc_status="pending",
        created_at=datetime.now(timezone.utc),
    )
    session.add(new_user)
    session.commit()
    session.refresh(new_user)

    token = create_access_token(new_user.user_id, "user")
    return {"token": token, "user_id": new_user.user_id}


@router.post("/login")
def login(body: LoginRequest, session: Session = Depends(get_session)):
    user = session.exec(
        select(User).where((User.username == body.username) | (User.email == body.username))
    ).first()

    if not user or not verify_password(body.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    token = create_access_token(user.user_id, user.role)
    return {"token": token}


@router.get("/me")
def get_me(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    db_user = session.get(User, user["id"])
    if not db_user:
        raise HTTPException(status_code=404, detail="User not found")

    return {
        "user_id": db_user.user_id,
        "username": db_user.username,
        "email": db_user.email,
        "full_name": db_user.full_name,
        "phone": db_user.phone,
        "role": db_user.role,
        "kyc_status": db_user.kyc_status,
    }


@router.put("/me")
def update_me(
    body: ProfileUpdateRequest,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    db_user = session.get(User, user["id"])
    if not db_user:
        raise HTTPException(status_code=404, detail="User not found")

    if body.username is not None and body.username != db_user.username:
        existing = session.exec(
            select(User).where(User.username == body.username)
        ).first()
        if existing:
            raise HTTPException(status_code=400, detail="Username already exists")
        db_user.username = body.username

    if body.email is not None and body.email != db_user.email:
        existing = session.exec(
            select(User).where(User.email == body.email)
        ).first()
        if existing:
            raise HTTPException(status_code=400, detail="Email already exists")
        db_user.email = body.email

    if body.full_name is not None:
        db_user.full_name = body.full_name

    if body.phone is not None:
        db_user.phone = body.phone

    session.add(db_user)
    session.commit()
    session.refresh(db_user)

    return {
        "updated": True,
        "user": {
            "user_id": db_user.user_id,
            "username": db_user.username,
            "email": db_user.email,
            "full_name": db_user.full_name,
            "phone": db_user.phone,
            "role": db_user.role,
            "kyc_status": db_user.kyc_status,
        },
    }


@router.put("/password")
def change_password(
    body: PasswordChangeRequest,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    db_user = session.get(User, user["id"])
    if not db_user:
        raise HTTPException(status_code=404, detail="User not found")

    if not verify_password(body.current_password, db_user.password_hash):
        raise HTTPException(status_code=400, detail="Current password is incorrect")

    db_user.password_hash = hash_password(body.new_password)
    session.add(db_user)
    session.commit()

    return {"updated": True}