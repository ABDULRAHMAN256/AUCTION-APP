# routes/kyc.py â€” KYC submission + admin review
from fastapi import APIRouter, HTTPException, Depends
from sqlmodel import Session, select
from database import get_session
from models import KYCDocument, User
from auth import get_current_user
from pydantic import BaseModel
from datetime import datetime, timezone

router = APIRouter()


class KYCCreate(BaseModel):
    document_type: str
    document_number: str
    file_path: str


class KYCReview(BaseModel):
    status: str  # 'approved' or 'rejected'


@router.get("/")
def list_kyc(
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Only admins can view KYC submissions")

    docs = session.exec(select(KYCDocument)).all()
    return [
        {
            "kyc_id": d.kyc_id,
            "user_id": d.user_id,
            "document_type": d.document_type,
            "document_number": d.document_number,
            "file_path": d.file_path,
            "status": d.status,
            "submitted_at": d.submitted_at.isoformat() if d.submitted_at else None,
            "reviewed_by": d.reviewed_by,
            "reviewed_at": d.reviewed_at.isoformat() if d.reviewed_at else None,
        }
        for d in docs
    ]


@router.post("/submit", status_code=201)
def submit_kyc(
    body: KYCCreate,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] == "admin":
        raise HTTPException(status_code=403, detail="Admins do not submit KYC")

    if user["role"] not in ("bidder", "seller", "both"):
        raise HTTPException(status_code=403, detail="Only bidders and sellers can submit KYC")

    doc = KYCDocument(
        user_id=user["id"],
        document_type=body.document_type,
        document_number=body.document_number,
        file_path=body.file_path,
        status="pending",
        submitted_at=datetime.now(timezone.utc),
    )
    session.add(doc)
    session.commit()
    session.refresh(doc)
    return {"kyc_id": doc.kyc_id}


@router.patch("/{kyc_id}/review")
def review_kyc(
    kyc_id: int,
    body: KYCReview,
    user: dict = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    if user["role"] != "admin":
        raise HTTPException(status_code=403, detail="Only admins can review KYC")

    if body.status not in ("approved", "rejected"):
        raise HTTPException(status_code=400, detail="status must be 'approved' or 'rejected'")

    doc = session.get(KYCDocument, kyc_id)
    if not doc:
        raise HTTPException(status_code=404, detail="KYC not found")

    doc.status = body.status
    doc.reviewed_by = user["id"]
    doc.reviewed_at = datetime.now(timezone.utc)

    target_user = session.get(User, doc.user_id)
    if target_user:
        target_user.kyc_status = body.status
        session.add(target_user)

    session.commit()
    return {
        "kyc_id": doc.kyc_id,
        "status": doc.status,
        "reviewed_by": doc.reviewed_by,
        "reviewed_at": doc.reviewed_at.isoformat() if doc.reviewed_at else None,
    }