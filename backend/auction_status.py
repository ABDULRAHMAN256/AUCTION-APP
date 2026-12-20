from datetime import datetime, timezone


def get_auction_status(
    status: str,
    start_time: datetime,
    end_time: datetime,
    now: datetime | None = None,
) -> str:
    stored_status = status.lower()
    if stored_status in ("sold", "draft"):
        return stored_status

    current_time = now or datetime.now(timezone.utc)
    if start_time.tzinfo is None:
        start_time = start_time.replace(tzinfo=timezone.utc)
    if end_time.tzinfo is None:
        end_time = end_time.replace(tzinfo=timezone.utc)

    if not end_time > current_time:
        return "ended"
    if start_time > current_time:
        return "upcoming"
    return "live"