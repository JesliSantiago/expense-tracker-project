# expense-tracker-project

A personal monthly budgeting app — a Flutter mobile frontend backed by a FastAPI Python API.

Each month gets its own **budget**, split into three sections, and every line tracks a
**projected** amount against an **actual** amount:

- **Income** — e.g. Salary / Wages
- **Savings** — e.g. Emergency Fund
- **Expenses** — grouped into categories (the app creates *Fixed Expenses* and *Variable Expenses* by default)

A summary view rolls these up into totals, net income, % of income saved, and disposable income.

## Structure

```
expense-tracker-project/
├── backend/                  # FastAPI REST API
│   ├── app/
│   │   ├── main.py           # App entry point, CORS, router registration
│   │   ├── config.py         # Settings loaded from .env
│   │   ├── database.py       # SQLAlchemy engine & session
│   │   ├── auth.py           # Password hashing, JWT creation & current-user dependency
│   │   ├── models/           # SQLAlchemy models (User, Budget, Income, Saving, Expense)
│   │   ├── schemas/          # Pydantic request/response schemas
│   │   └── routes/           # API endpoints, one module per resource
│   ├── alembic/              # Migration scaffolding (no migrations yet)
│   ├── requirements.txt
│   ├── Procfile              # Start command for Heroku/Railway-style hosts
│   ├── .env                  # Local secrets (git-ignored)
│   └── .env.example          # Template — safe to commit
└── mobile/                   # Flutter app
    └── lib/
        ├── main.dart         # Entry point; routes to Login or Home based on saved token
        ├── config/           # API base URL
        ├── models/           # Dart data classes mirroring the API
        ├── services/         # API client (auth, budgets) & local name suggestions
        ├── screens/          # Login, Register, Home, Budget detail
        ├── widgets/          # Add-entry sheet, entry tile, summary card
        └── theme/            # App colours
```

## Backend setup

```bash
cd backend
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env        # then set SECRET_KEY to a long random string
uvicorn app.main:app --reload
```

Tables are created automatically on startup. Interactive API docs are at
`http://localhost:8000/docs` once running.

### API overview

All endpoints except `/health` and `/auth/*` require an `Authorization: Bearer <token>` header.
Users can only access their own budgets.

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Health check |
| POST | `/auth/register` | Create an account |
| POST | `/auth/login` | Get a JWT access token |
| GET, POST | `/budgets` | List / create budgets (one per month & year) |
| GET, PATCH, DELETE | `/budgets/{id}` | Read / update / delete a budget |
| GET, POST | `/budgets/{id}/income` | List / add income entries |
| PATCH, DELETE | `/budgets/{id}/income/{entry_id}` | Update / delete an income entry |
| GET, POST | `/budgets/{id}/savings` | List / add saving entries |
| PATCH, DELETE | `/budgets/{id}/savings/{entry_id}` | Update / delete a saving entry |
| GET, POST | `/budgets/{id}/expenses/categories` | List (with items) / add expense categories |
| PATCH, DELETE | `/budgets/{id}/expenses/categories/{cat_id}` | Update / delete a category |
| POST | `/budgets/{id}/expenses/categories/{cat_id}/items` | Add an expense item |
| PATCH, DELETE | `/budgets/{id}/expenses/items/{item_id}` | Update / delete an expense item |
| GET | `/budgets/{id}/summary` | Totals, net, % saved, disposable income |

## Mobile setup

Requires the Flutter SDK (Dart >= 3.0).

```bash
cd mobile
flutter pub get
flutter run
```

The app talks to the backend at the URL in `mobile/lib/config/api_config.dart`
(default `http://localhost:8000`). Change it depending on where you run the app:

- **Windows / web / iOS simulator:** `http://localhost:8000`
- **Android emulator:** `http://10.0.2.2:8000`
- **Physical device:** your computer's LAN IP, e.g. `http://192.168.x.x:8000`
  (start the backend with `uvicorn app.main:app --host 0.0.0.0 --reload`)

## Database

Uses SQLite locally by default (`backend/expense_tracker.db`, git-ignored). To switch to
PostgreSQL, update `DATABASE_URL` in `.env`:

```
DATABASE_URL=postgresql://user:password@localhost:5432/expense_tracker
```

## Deployment

`backend/Procfile` runs `uvicorn app.main:app --host 0.0.0.0 --port $PORT`. On the host, set
`SECRET_KEY`, `DATABASE_URL` (use PostgreSQL — SQLite files don't persist on most platforms),
`DEBUG=false`, and `ALLOWED_ORIGINS`.
