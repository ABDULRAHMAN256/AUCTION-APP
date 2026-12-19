# Backend: Public Asset Auction API

FastAPI + SQLite + SQLModel. Swagger UI is generated automatically at `/docs`.

## Run it (Python 3.11+)

```bash
cd backend
python -m venv venv
# Windows:
.\venv\Scripts\Activate.ps1
# macOS/Linux:
# source venv/bin/activate

pip install -r requirements.txt
python seed.py                         # creates auction.db with demo data
uvicorn main:app --reload --port 3000
```

Open http://localhost:3000/docs to try every endpoint.

To reseed from scratch: stop the server, delete `auction.db`, run `python seed.py` again.

## Demo logins

| Username | Password | Role |
|---|---|---|
| admin | admin123 | admin |
| seller_mot | seller123 | seller |
| seller_lands | seller123 | seller |
| bidder_john | bidder123 | bidder |

In Swagger, call `POST /api/v1/auth/login`, copy the `token`, click **Authorize** and paste it.

## Files

`main.py` app and routers Â· `models.py` tables Â· `database.py` engine Â· `auth.py` JWT and bcrypt Â· `seed.py` demo data Â· `routes/` one file per area.

See the top-level README for the full endpoint table.
