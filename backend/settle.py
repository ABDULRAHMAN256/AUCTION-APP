# settle.py - turns finished auctions into sales
from sqlmodel import Session, select
from models import Asset, Bid, Transaction
from auction_status import get_auction_status


def settle_ended(session: Session):
    for asset in session.exec(select(Asset).where(Asset.status != "sold")).all():
        if get_auction_status(asset.status, asset.start_time, asset.end_time) != "ended":
            continue
        top = session.exec(
            select(Bid).where(Bid.asset_id == asset.asset_id).order_by(Bid.bid_amount.desc())
        ).first()
        if not top or top.bid_amount < asset.reserve_price:
            continue
        session.add(Transaction(asset_id=asset.asset_id, buyer_id=top.user_id, final_amount=top.bid_amount))
        asset.status = "sold"
        session.add(asset)
    session.commit()