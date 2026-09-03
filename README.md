# AI Crisis War Room

Local fire-incident decision support with a map-first operations dashboard, persistent event storage, deterministic incident aggregation, explainable response actions, and optional YOLO video analysis.

## Run

On Windows, run:

```powershell
.\run.ps1
```

Or double-click `run.bat`. The launcher creates `.venv`, installs the Python packages, builds the Next.js dashboard when its sources change, and serves the dashboard and API from one FastAPI process. It starts at `http://127.0.0.1:8000`, or selects the next available port when 8000 is occupied.

Prerequisites: Python 3.11+ and Node.js 20+.

Set a specific port when needed:

```powershell
$env:WAR_ROOM_PORT = 8010
.\run.ps1
```

## Features

- SQLite event persistence with no external service.
- Rolling 24-hour operational window, configurable with `INCIDENT_WINDOW_HOURS`.
- Location-based incident aggregation with stable first/last-seen timestamps.
- Low, medium, high, and critical severity rules.
- Active, acknowledged, and resolved incident lifecycle.
- Responsive live map, incident ledger, analytics, and report intake views.
- Search and lifecycle filters with acknowledge, resolve, and reopen actions.
- Consistent snapshot API for signals, incidents, actions, and metrics.
- Streamed video uploads with size enforcement and background job status.

Data is stored in `backend/data/war_room.db`. Use **Load demo** on the Reports page for a populated example.

## Optional vision support

The core dashboard intentionally does not install the large computer-vision packages. Enable the included fire/smoke model with:

```powershell
.\.venv\Scripts\python.exe -m pip install -r backend\requirements-vision.txt
```

The model is loaded from `backend/models/fire_smoke.pt`. No extra dataset is required to run inference. A labeled validation dataset or representative incident videos would be needed to measure accuracy, calibrate thresholds, or retrain the model.

## Development

Install frontend and backend development tools:

```powershell
npm install
.\.venv\Scripts\python.exe -m pip install -r backend\requirements-dev.txt
```

Run verification:

```powershell
.\.venv\Scripts\python.exe -m ruff check backend tests scripts
.\.venv\Scripts\python.exe -m pytest
npm run typecheck
npm run build
```

Browser interaction tests use Playwright:

```powershell
npx playwright install chromium
npm run test:ui
```

With the application running, the API contract check is:

```powershell
$env:WAR_ROOM_URL = "http://127.0.0.1:8000"
.\.venv\Scripts\python.exe scripts\contract_test.py
```

Interactive API documentation is available at `/docs`. The concise contract is in `docs/api_contract.md`.
