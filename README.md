# Public Asset Auction and Bidding System

A real-time auction platform for Uganda public assets: government vehicles, land, and equipment. Sellers list assets, bidders register, complete KYC, place deposits, and bid. Every bid is recorded atomically with `BEGIN IMMEDIATE` to prevent race conditions. The auction engine is FastAPI + SQLite + SQLModel, and the mobile client is Flutter.

## Group Members
| Name | Registration No. | Course | Role |
|------|------------------|--------|------|
| Kivumbi Adrian | 241-21301-7621 | BIT DAY | Backend Lead |
| Odong Jamil | 241-22302-7141 | BIT DAY | Flutter Lead |
| Nabukeera Mariam | 241-22302-7041 | BIT DAY | Analyst & Integration Lead |

## Project Idea

Government agencies in Uganda auction off surplus assets (old vehicles, unused land, decommissioned equipment) through slow, physical, paper-based processes. Bidders must travel to central locations, sometimes hundreds of kilometres, to attend auctions that end in minutes. Bid amounts are recorded on paper and later transcribed, opening the door to errors and fraud.

This system digitises the workflow:

- **Sellers** post assets with descriptions, images, reserve prices, and schedules
- **Bidders** register, submit KYC, place deposits, and bid from their phones
- **Admins** approve KYC documents and monitor auctions
- **Every bid, deposit, and transaction** is stored in a relational database

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | Python 3.13 Ãƒâ€šÃ‚Â· FastAPI Ãƒâ€šÃ‚Â· Uvicorn |
| Database | SQLite (file: `backend/auction.db`) |
| ORM | SQLModel (Pydantic + SQLAlchemy) |
| Auth | JWT (`python-jose`) + `bcrypt` |
| API Docs | OpenAPI 3 auto-generated Ãƒâ€šÃ‚Â· Swagger UI at `/docs` |
| Mobile | Flutter (`http`, `shared_preferences`, `intl`) |

## Repository Layout

```
backend/   FastAPI server and database (see backend/README.md for run steps)
app/       Flutter project
docs/      Design document, ERD image, API documentation
```

## Screenshots

Add one screenshot per main screen here (save the images in `docs/screenshots/`):

| Login | Home | Create listing |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Home](docs/screenshots/home.png) | ![Create](docs/screenshots/create.png) |

| Auction details | My bids | Settings |
|---|---|---|
| ![Details](docs/screenshots/details.png) | ![My bids](docs/screenshots/my_bids.png) | ![Settings](docs/screenshots/settings.png) |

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
python seed.py              # creates auction.db and seeds demo data
uvicorn main:app --reload --port 3000
```

- API base URL: `http://localhost:3000/api`
- Swagger UI: `http://localhost:3000/docs`
- Health check: `GET /api/health`

To reseed from scratch, stop the server, delete `backend/auction.db`, and run `python seed.py` again.

## Quick Start: Flutter

```bash
cd app
flutter pub get
flutter run
```

Packages used: `http`, `shared_preferences`, `intl`, `image_picker`.

The backend address is set in `lib/core/constants/api_config.dart`. It currently points at the hosted server:

```dart
static const String baseUrl = "https://auction-app-1-9enp.onrender.com";
```

To test against your own machine instead, change it to:

| Where the app runs | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:3000` |
| iOS simulator | `http://localhost:3000` |
| Physical phone (same Wi-Fi) | `http://<your-PC-LAN-IP>:3000` |

For a physical phone, start Uvicorn with `--host 0.0.0.0`. Note that a free Render instance sleeps when idle, so the first request after a pause can take a while.

### App screens

Splash ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ Login / Register ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ bottom-navigation shell with five tabs:

| Tab | Screen | What it does |
|---|---|---|
| Home | `HomeScreen` | Browse and search auctions (cards with live countdown), open auction details |
| Create | `CreateScreen` | Create a listing: category, prices, increment, schedule, images |
| Listings | `ListingsScreen` | The user's own listings, with editing |
| My Bids | `MyBidsScreen` | Bid history of the logged-in user |
| Settings | `ProfileScreen` | Edit profile, change password, theme (light/dark/system), language, log out |

The JWT is stored in `shared_preferences` and sent as a Bearer token by every service.

## Demo Accounts (created by `seed.py`)

| Username | Password | Role | KYC |
|---|---|---|---|
| `admin` | `admin123` | admin | approved |
| `seller_mot` | `seller123` | seller | approved |
| `seller_lands` | `seller123` | seller | approved |
| `bidder_john` | `bidder123` | bidder | approved |

Seed data: 3 categories (Vehicles, Real Estate, Equipment) and 3 assets (Toyota Land Cruiser V8 and JCB 3CX Backhoe are live; Plot 0.5 Acres Kololo is scheduled).

New users created through `/api/v1/auth/register` get role `user` and KYC status `pending`. Login accepts either username or email.

## API Overview

All endpoints except `register`, `login`, and `health` need the header `Authorization: Bearer <token>`.

| Area | Method & Path | Notes |
|---|---|---|
| System | `GET /api/health` | Returns `{"ok": true}` |
| Auth | `POST /api/v1/auth/register` | Returns `token`, `user_id` |
| | `POST /api/v1/auth/login` | Returns `token` (valid 24 h) |
| | `GET /api/v1/auth/me` | Current profile |
| | `PUT /api/v1/auth/me` | Update name, username, email, phone |
| | `PUT /api/v1/auth/password` | Needs `current_password`, `new_password` |
| Assets | `GET /api/v1/assets/` | Filters: `category` (id or name), `search`, `status` |
| | `GET /api/v1/assets/mine` | Listings of the logged-in seller |
| | `GET /api/v1/assets/{id}` | Asset plus its images |
| | `POST /api/v1/assets/` | Create listing (starts as `scheduled`) |
| | `PUT /api/v1/assets/{id}` | Owner or admin; sold assets are immutable |
| | `DELETE /api/v1/assets/{id}` | Owner or admin; active assets cannot be deleted |
| Bids | `POST /api/v1/` | Body: `asset_id`, `bid_amount` (atomic) |
| | `GET /api/v1/assets/{id}/bids` | Bids on an asset, highest first |
| | `GET /api/v1/users/me/bids` | The user's own bids |
| KYC | `POST /api/v1/kyc/` | Submit a document |
| | `POST /api/v1/kyc/{id}/approve` | Admin only; sets user `kyc_status` to approved |
| Deposits | `POST /api/v1/deposits/` | Record a deposit for an asset |
| | `GET /api/v1/deposits/me` | The user's deposits |
| Transactions | `GET /api/v1/transactions/me` | The user's purchases |

## How Atomic Bidding Works

`POST /api/v1/` (in `routes/bids.py`) opens a raw connection and runs `BEGIN IMMEDIATE`, which takes SQLite's write lock before anything is read. Inside that lock it:

1. Loads the asset's `current_price`, `status`, `end_time`, `min_increment`, `seller_id`
2. Rejects the bid if the bidder is the seller, the asset is not `live`, the auction has ended, or the amount is below `current_price + min_increment`
3. Inserts the bid and updates `assets.current_price`
4. Commits

Two bidders submitting at the same moment are therefore serialised: the second one sees the first one's price and is validated against it. If the lock cannot be taken, the API returns `409 Auction is busy, retry`.

## Database

Tables (defined in `models.py`): `users`, `categories`, `assets`, `asset_images`, `bids`, `kyc_documents`, `deposits`, `transactions`.

## Project Structure

```
backend/
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ main.py            # FastAPI app, CORS, router registration
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ database.py        # engine, init_db(), get_session()
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ models.py          # SQLModel tables + request schemas
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ auth.py            # password hashing, JWT creation/validation
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ seed.py            # demo data
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ requirements.txt
ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ routes/
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ __init__.py
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ auth.py        # /api/v1/auth
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ assets.py      # /api/v1/assets
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ bids.py        # /api (bids)
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ kyc.py         # /api/v1/kyc
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ deposits.py    # /api/v1/deposits
    ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ transactions.py# /api/v1/transactions

app/lib/
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ main.dart                 # app entry, light/dark theme
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ core/
ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬Å¡   ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ constants/api_config.dart
ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬Å¡   ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ theme/                # app_theme.dart, theme_controller.dart
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ models/                   # auction.dart, auction_details.dart, bid.dart
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ services/                 # auth, auction, bid, bid_history
ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ widgets/auction_card.dart # live countdown + status badge
ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ screens/
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ splash/
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ auth/                 # login, register
    ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬Å¡   ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ home/             # app_shell, home_screen
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ create/  listings/  my_bids/
    ÃƒÂ¢Ã¢â‚¬ÂÃ…â€œÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ auctions/             # auction detail, notifications
    ÃƒÂ¢Ã¢â‚¬ÂÃ¢â‚¬ÂÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ profile/              # settings, edit profile, security, theme, language
```

## Known Limitations

- Auction status is not changed automatically. Nothing moves assets from `scheduled` to `live` or from `live` to `sold`, and no `transactions` row is created when an auction ends. The mobile app shows an expired live auction as "ended" on the client side only.
- KYC approval is required to bid (see routes/bids.py).
- Deposits are recorded as `paid` without verifying a real payment.
- Updates are fetched by the client; there is no WebSocket endpoint yet.
- `SECRET_KEY` in `auth.py` is hard-coded and CORS allows all origins. Move the key to an environment variable (`python-dotenv` is already installed) before any real deployment.
- Listing images are not uploaded. `CreateScreen` sends the picked files' local device paths, which only exist on the seller's phone, so other users see the "Image unavailable" placeholder. Images need an upload endpoint (or URLs) first.
- Filtering by category in the app sends the category name, but the app's names ("Land & Property", "Heavy Machinery") differ from the database's ("Real Estate", "Equipment"), so that filter returns nothing. Creating a listing is unaffected because it maps names to IDs 1 to 3.
- Only English is available in the language screen, and the theme choice is not saved between app launches.
