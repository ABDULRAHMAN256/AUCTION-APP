# Roles & Access Control

## Accounts
| Account | Who | Can do | Cannot do |
|---|---|---|---|
| Admin | Overseer / referee | Review KYC, moderate assets (update/delete any), profile | Bid, create listing, deposit, submit KYC |
| Basic user (`both`) | Bid + sell in one account | Bid, create listings, own listings, My Bids, deposits, KYC submit | Review KYC, moderate others' assets |
| `bidder` (optional) | Bid-only | Place bids, My Bids | Create listings |
| `seller` (optional) | Sell-only | Create/edit/delete own listings | Place bids |

New registrations default to `both`. `admin` cannot self-register.

## App tabs by role
| Role | Bottom tabs |
|---|---|
| admin | Home · Admin · Settings |
| both | Home · Create · Listings · My Bids · Settings |
| bidder | Home · My Bids · Settings |
| seller | Home · Create · Listings · Settings |

## Backend enforcement (403s)
| Endpoint | admin | both | bidder | seller |
|---|:---:|:---:|:---:|:---:|
| `POST /api/v1/` bid | ❌ 403 | ✅ | ✅ | ❌ 403 |
| `POST /api/v1/assets/` create | ❌ 403 | ✅ | ❌ 403 | ✅ |
| `PUT/DELETE /assets/{id}` | ✅ any | ✅ own | ❌ 403 | ✅ own |
| `GET /assets/mine` | ✅ | ✅ | ❌ 403 | ✅ |
| `GET /users/me/bids` | ❌ 403 | ✅ | ✅ | ❌ 403 |
| `POST /kyc/submit` | ❌ 403 | ✅ | ✅ | ✅ |
| `GET /kyc/` + `PATCH /kyc/{id}/review` | ✅ | ❌ 403 | ❌ 403 | ❌ 403 |
| `POST /deposits/` + `GET /deposits/me` | ❌ 403 | ✅ | ✅ | ❌ 403 |
| `GET /transactions/me` | ❌ 403 | ✅ | ✅ | ❌ 403 |

## Iron Rule — admin is a referee, not a player
- Admin cannot bid, list assets, deposit, or submit KYC
- Only admin can review KYC
- Admin can moderate (update/delete) any asset

## Seed accounts
| Username | Password | Role |
|---|---|---|
| admin | admin123 | admin |
| seller_mot | seller123 | seller |
| seller_lands | seller123 | seller |
| bidder_john | bidder123 | both |