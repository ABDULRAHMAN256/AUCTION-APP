# Public Asset Auction and Bidding System

A real-time auction platform for Uganda public assets: government vehicles, land, and equipment. Sellers list assets, bidders register and bid. Every bid is recorded atomically with `BEGIN IMMEDIATE` to prevent race conditions. The auction engine is FastAPI + SQLite + SQLModel, and the mobile client is Flutter.

## Group Members
| Name | Registration No. | Course | Role |
|------|------------------|--------|------|
| Kivumbi Adrian | 241-21301-7621 | BCS DAY | Backend Lead |
| Odong Jamil | 241-22302-7141 | BIT DAY | Flutter Lead |
| Nabukeera Mariam | 241-22302-7041 | BIT DAY | Analyst & Integration Lead |

## Live Demo

**App:** https://coruscating-kringle-2d6cd3.netlify.app/

Log in as `seller_mot` / `seller123` to create listings, or `bidder_john` / `bidder123` to bid, or 'admin' / 'admin123' to manage the requests

## Project Idea

Government agencies in Uganda auction off surplus assets (old vehicles, unused land, decommissioned equipment) through slow, physical, paper-based processes. Bidders must travel to central locations, sometimes hundreds of kilometres, to attend auctions that end in minutes. Bid amounts are recorded on paper and later transcribed, opening the door to errors and fraud.

This system digitises the workflow:

- **Sellers** post assets with descriptions, images, reserve prices, and schedules
- **Bidders** register and bid from their phones (KYC and deposits are available in the API)
- **Admins** approve KYC documents and monitor auctions
- **Every bid, deposit, and transaction** is stored in a relational database

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | Python · FastAPI · Uvicorn |
| Database | SQLite (file: `backend/auction.db`) |
| ORM | SQLModel (Pydantic + SQLAlchemy) |
| Auth | JWT (`python-jose`) + `bcrypt` |
| API Docs | OpenAPI 3 auto-generated · Swagger UI at `/docs` |
| Mobile | Flutter (`http`, `shared_preferences`, `intl`) |

## Repository Layout

```
backend/   FastAPI server and database (see backend/README.md for run steps)
auction_app/  Flutter project
docs/      Design document, ERD image, API documentation
```

## Screenshots

| Login | Home | Create listing |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Home](docs/screenshots/home.png) | ![Create](docs/screenshots/create.png) |

| Admin dashboard | My bids | Settings |
|---|---|---|
| ![Admin](docs/screenshots/admin.png) | ![My bids](docs/screenshots/my_bids.png) | ![Settings](docs/screenshots/settings.png) |

## Quick Start: Backend

**Requirements:** Python 3.11+

```bash
cd backend
python -m venv venv
# Windows:
.\venv\Scripts\Activate.ps1
# macOS/Linux:
# source venv/bin/activate

pip install -r requirements.txt
uvicorn main:app --reload --port 3000
```

- API base URL: `http://localhost:3000/api`
- Swagger UI: `http://localhost:3000/docs`
- Health check: `GET /api/health`

Demo data is added on first start. To reset it, stop the server, delete `backend/auction.db` and start it again.

## Quick Start: Flutter

```bash
cd auction_app
flutter pub get
flutter run
```

Packages used: `http`, `shared_preferences`, `intl`, `image_picker`.

The backend address is set in `lib/core/constants/api_config.dart`. It currently points at the hosted server:

```dart
static const String baseUrl = "https://abdulrahman256.pythonanywhere.com";
```

To test against your own machine instead, change it to:

| Where the app runs | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:3000` |
| iOS simulator | `http://localhost:3000` |
| Physical phone (same Wi-Fi) | `http://<your-PC-LAN-IP>:3000` |

For a physical phone, start Uvicorn with `--host 0.0.0.0`. Note that a free Render instance sleeps when idle, so the first request after a pause can take a while.

### App screens

Splash → Login / Register → bottom navigation, with tabs that depend on the role (see [Roles](#roles-and-access-control)).

| Screen | What it does |
|---|---|
| Home | Browse, search and filter auctions, and open auction details |
| Create | Create a listing with category, prices, schedule and photos |
| Listings | The seller's own listings, with edit and delete |
| My Bids | The bidder's bid history |
| Bids | Bids received on the seller's listings |
| Admin | Review KYC and delete listings |
| Settings | Profile, password, theme, language and log out |

The JWT is stored in `shared_preferences` and sent as a Bearer token by every service.

## Demo Accounts (created by `seed.py`)

| Username | Password | Role | KYC |
|---|---|---|---|
| `admin` | `admin123` | admin | approved |
| `seller_mot` | `seller123` | seller | approved |
| `seller_lands` | `seller123` | seller | approved |
| `bidder_john` | `bidder123` | bidder | approved |

Seed data: 3 categories (Vehicles, Real Estate, Equipment) and 3 assets (Toyota Land Cruiser V8 and JCB 3CX Backhoe are live; Plot 0.5 Acres Kololo is scheduled).

The app registers new users as `bidder`. They are approved automatically for the demo. Login accepts either username or email.

## Roles and Access Control

| Role | Can do | Cannot do | Tabs |
|---|---|---|---|
| `admin` | Review KYC, update or delete any asset | Bid, create listings, deposit, submit KYC | Home, Admin, Settings |
| `both` | Buy and sell in one account | Review KYC, change others' assets | Home, Create, Listings, My Bids, Bids, Settings |
| `bidder` | Bid, deposit, see own bids | Create listings | Home, My Bids, Settings |
| `seller` | Create, edit and delete own listings | Bid, deposit | Home, Create, Listings, Bids, Settings |

`admin` cannot self-register. A request from the wrong role returns `403`.

## API Overview

All endpoints except health, register, login and email verification need the header `Authorization: Bearer <token>`.

| Area | Method and path | Notes |
|---|---|---|
| System | `GET /api/health` | Returns `{"ok": true}` |
| Auth | `POST /api/v1/auth/register` | Returns `token`, `user_id`, `role` |
| | `POST /api/v1/auth/login` | Username or email; token valid 24 h |
| | `GET`, `PUT /api/v1/auth/me` | View or update profile |
| | `PUT /api/v1/auth/password` | `current_password`, `new_password` |
| | `POST /api/v1/auth/send-verification-email` | Demo: returns the code |
| | `POST /api/v1/auth/verify-email` | `email`, `code` |
| Assets | `GET /api/v1/assets/` | Filters: `category` (id or name), `search`, `status` |
| | `GET /api/v1/assets/mine` | Seller's listings |
| | `GET /api/v1/assets/{id}` | Asset with images |
| | `POST /api/v1/assets/` | Create a listing |
| | `POST /api/v1/assets/{id}/images` | Owner uploads a JPG, PNG or WEBP (max 5 MB) |
| | `PUT /api/v1/assets/{id}` | Owner or admin |
| | `DELETE /api/v1/assets/{id}` | Owner or admin; live auctions cannot be deleted |
| Bids | `POST /api/v1/` | `asset_id`, `bid_amount` |
| | `GET /api/v1/assets/{id}/bids` | Highest first |
| | `GET /api/v1/users/me/bids` | Own bids |
| KYC | `POST /api/v1/kyc/submit` | Submit a document |
| | `GET /api/v1/kyc/` | Admin only |
| | `PATCH /api/v1/kyc/{id}/review` | Admin only: `approved` or `rejected` |
| Deposits | `POST /api/v1/deposits/` | Record a deposit |
| | `GET /api/v1/deposits/me` | Own deposits |
| Transactions | `GET /api/v1/transactions/me` | Own purchases |

## How Atomic Bidding Works

`POST /api/v1/` (in `routes/bids.py`) opens a raw connection and runs `BEGIN IMMEDIATE`, which takes SQLite's write lock before anything is read. Inside that lock it:

1. Loads the asset's `current_price`, `status`, `start_time`, `end_time`, `min_increment`, `seller_id`
2. Rejects the bid if the bidder is the seller, the auction is not `live`, or the amount is below `current_price + min_increment`
3. Inserts the bid and updates `assets.current_price`
4. Commits

Two bidders submitting at the same moment are therefore serialised: the second one sees the first one's price and is validated against it. If the lock cannot be taken, the API returns `409 Auction is busy, retry`.

## Database

Tables (defined in `models.py`): `users`, `categories`, `assets`, `asset_images`, `bids`, `kyc_documents`, `deposits`, `transactions`.

## Project Structure

```
backend/
├── main.py            # FastAPI app, CORS, router registration
├── database.py        # engine, init_db(), get_session()
├── models.py          # SQLModel tables + request schemas
├── auth.py            # password hashing, JWT creation/validation
├── seed.py            # demo data
├── settle.py          # marks finished auctions as sold
├── auction_status.py  # upcoming / live / ended
├── requirements.txt
└── routes/
    ├── __init__.py
    ├── auth.py          # /api/v1/auth
    ├── assets.py        # /api/v1/assets
    ├── bids.py          # /api (bids)
    ├── kyc.py           # /api/v1/kyc
    ├── deposits.py      # /api/v1/deposits
    └── transactions.py  # /api/v1/transactions

auction_app/lib/
├── main.dart                 # app entry, light/dark theme
├── core/
│   ├── constants/api_config.dart
│   └── theme/                # app_theme.dart, theme_controller.dart
├── models/                   # auction.dart, auction_details.dart, bid.dart
├── services/                 # auth, auction, bid, bid_history
├── widgets/auction_card.dart # live countdown + status badge
└── screens/
    ├── splash/
    ├── auth/                 # login, register
    ├── home/                 # app_shell, home_screen
    ├── create/  listings/  my_bids/
    ├── auctions/             # auction detail, notifications
    └── profile/              # settings, edit profile, security, theme, language
```

## Known Limitations

- Sales are recorded when listings or purchases are next requested, not at the exact end time.
- New accounts, and non-admin accounts at login, are approved automatically, with no real identity or email check.
- The app has no screens for KYC submission, deposits or won auctions.
- Deposits do not verify a real payment.
- Categories are fixed in the app.
- There are no live push updates; the app fetches data.
- `SECRET_KEY` is hard-coded and CORS allows all origins.
- Only English is available, and the theme choice is not saved.
- On the free hosting plan, new data and uploaded photos are lost on restart or redeploy.
