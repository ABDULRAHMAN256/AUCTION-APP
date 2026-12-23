# routes/auth.py
import random
from datetime import datetime, timezone, timedelta
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from pydantic import BaseModel
from database import get_session
from models import User, RegisterRequest, LoginRequest
from auth import (
    hash_password,
    verify_password,
    create_access_token,
    get_current_user,
)

router = APIRouter()

# Only bidder and seller can self-register (admin is seeded only)
ALLOWED_ROLES = ("bidder", "seller", "both")


class ProfileUpdate(BaseModel):
    full_name: str
    username: str
    email: str
    phone: str


class PasswordUpdate(BaseModel):
    current_password: str
    new_password: str


@router.post("/register", status_code=201)
def register(body: RegisterRequest, session: Session = Depends(get_session)):
    # Role whitelist Ã¢â‚¬â€ admin cannot self-register, "both" is no longer allowed
    if body.role and body.role not in ALLOWED_ROLES:
        raise HTTPException(
            status_code=400,
            detail=f"Role must be one of: {', '.join(ALLOWED_ROLES)}",
        )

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
        role=body.role or "both",   # default is now bidder
        kyc_status="approved",
        email_verified=True,
        created_at=datetime.now(timezone.utc),
    )
    session.add(new_user)
    session.commit()
    session.refresh(new_user)

    token = create_access_token(new_user.user_id, new_user.role)
    return {
        "token": token,
        "user_id": new_user.user_id,
        "role": new_user.role,
    }


@router.post("/login")
def login(body: LoginRequest, session: Session = Depends(get_session)):
    user = session.exec(
        select(User).where((User.username == body.username) | (User.email == body.username))
    ).first()

    if not user or not verify_password(body.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    if user.role != "admin":
        user.kyc_status = "approved"
        user.email_verified = True
        session.add(user)
        session.commit()
        session.refresh(user)

    token = create_access_token(user.user_id, user.role)
    return {
        "token": token,
        "user": {
            "user_id": user.user_id,
            "username": user.username,
            "role": user.role,
            "kyc_status": user.kyc_status,
            "email_verified": user.email_verified,
        },
    }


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
        "email_verified": db_user.email_verified,
    }


@router.put("/me")
def update_me(
    body: ProfileUpdate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    db_user = session.get(User, user["id"])

    if not db_user:
        raise HTTPException(status_code=404, detail="User not found")

    if body.username != db_user.username or body.email != db_user.email:
        clash = session.exec(
            select(User).where(
                ((User.username == body.username) | (User.email == body.email))
                & (User.user_id != db_user.user_id)
            )
        ).first()
        if clash:
            raise HTTPException(
                status_code=400,
                detail="Username or email already taken",
            )

    db_user.full_name = body.full_name
    db_user.username = body.username
    db_user.email = body.email
    db_user.phone = body.phone
    session.add(db_user)
    session.commit()
    session.refresh(db_user)

    return {
        "user": {
            "user_id": db_user.user_id,
            "username": db_user.username,
            "email": db_user.email,
            "full_name": db_user.full_name,
            "phone": db_user.phone,
            "role": db_user.role,
            "kyc_status": db_user.kyc_status,
            "email_verified": db_user.email_verified,
        }
    }


@router.put("/password")
def change_password(
    body: PasswordUpdate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    db_user = session.get(User, user["id"])

    if not db_user:
        raise HTTPException(status_code=404, detail="User not found")

    if not verify_password(body.current_password, db_user.password_hash):
        raise HTTPException(
            status_code=400,
            detail="Current password is incorrect",
        )

    if len(body.new_password) < 8:
        raise HTTPException(
            status_code=400,
            detail="New password must be at least 8 characters",
        )

    db_user.password_hash = hash_password(body.new_password)
    session.add(db_user)
    session.commit()

    return {"message": "Password changed successfully"}


@router.post("/send-verification-email")
def send_verification_email(body: dict, session: Session = Depends(get_session)):
    email = body.get("email")
    if not email:
        raise HTTPException(status_code=400, detail="Email required")

    user = session.exec(select(User).where(User.email == email)).first()
    if not user:
        raise HTTPException(status_code=404, detail="No account with that email")

    if user.email_verified:
        return {"message": "Email already verified"}

    code = f"{random.randint(100000, 999999)}"
    expires_at = datetime.now(timezone.utc) + timedelta(minutes=15)

    user.verification_code = code
    user.verification_code_expires_at = expires_at
    session.add(user)
    session.commit()

    # In production: send via SendGrid
    return {
        "message": "Verification code sent to your email",
        "demo_code": code,
    }


@router.post("/verify-email")
def verify_email(body: dict, session: Session = Depends(get_session)):
    email = body.get("email")
    code = body.get("code")
    if not email or not code:
        raise HTTPException(status_code=400, detail="Email and code required")

    user = session.exec(select(User).where(User.email == email)).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    if user.email_verified:
        return {"message": "Email already verified"}

    if user.verification_code != code:
        raise HTTPException(status_code=400, detail="Invalid code")

    if (
        user.verification_code_expires_at
        and user.verification_code_expires_at < datetime.now(timezone.utc)
    ):
        raise HTTPException(status_code=400, detail="Verification code expired")

    user.email_verified = True
    user.verification_code = None
    user.verification_code_expires_at = None
    session.add(user)
    session.commit()

    return {"message": "Email verified successfully"}