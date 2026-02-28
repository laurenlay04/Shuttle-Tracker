# data-setup.md — Local Backend Setup Guide
**TXST Bobcat Shuttle App — OTP2 Routing Server**

Follow this guide top-to-bottom on a fresh machine. By the end you will have:
- Docker Desktop installed and running
- All required data files in the correct directory
- A built OTP2 routing graph (`graph.obj`)
- The OTP2 server running at `http://localhost:8080`
- The Flask live-vehicle server running at `http://localhost:5001`
---

## About the GTFS Data

The TXST GTFS feed covers **Spring 2026 semester only**:

| Field | Value |
|---|---|
| Agency | Bobcat Shuttle (`BobcatShuttle`) |
| Feed valid | January 19, 2026 — May 4, 2026 |
| Routes | 30 routes (campus, off-campus, evening, night, Saturday) |
| Stops | 57 stops + 3 parent stations (Quad, LBJ, THH) |
| Service days | Mon–Thu · Friday · Saturday (three separate service calendars) |

> ⚠️ **The feed expires May 4, 2026.** After that, OTP2 loads but returns no trip results. Re-download and rebuild at the start of each new semester — see [Rebuilding for a New Semester](#rebuilding-for-a-new-semester).

### Route Reference

| # | Route Name | Type | | # | Route Name | Type |
|---|---|---|---|---|---|---|
| 10 | UFCU Stadium | Campus | | 44 | Ranch Road/Craddock/Holland | Evening |
| 11 | Thorpe Express | Campus | | 45 | Campus Connect | Evening |
| 12 | Bobcat Village | Campus | | 46 | Wonder World | Evening |
| 14 | Campus Loop | Campus | | 47 | Commuter Connect | Evening |
| 15 | West Loop | Campus | | 50 | Night East | Night |
| 20 | Aquarena Springs | Off-Campus | | 52 | Night North | Night |
| 21 | Blanco River | Off-Campus | | 54 | Night West | Night |
| 22 | Mill Street | Off-Campus | | 55 | Night Campus | Night |
| 23 | Post Road | Off-Campus | | 56 | Night South | Night |
| 24 | Craddock | Off-Campus | | 57 | Night Commuter | Night |
| 25 | Ranch Road | Off-Campus | | 63 | San Marcos North/East | Night |
| 26 | Wonder World | Off-Campus | | 64 | San Marcos West | Night |
| 28 | Holland | Off-Campus | | 68 | San Marcos Marketplace | Saturday |
| 40 | Aquarena/Blanco | Evening | | | | |
| 42 | Mill/Post | Evening | | | | |

### Key Stop IDs (for GraphQL queries)

| Stop ID | Stop Name |
|---|---|
| `BobcatShuttle:Quad` | Quad Bus Loop *(parent station)* |
| `BobcatShuttle:Quad1` – `Quad5` | Quad Bays 1–5 |
| `BobcatShuttle:LBJ` | LBJ Student Center Bus Loop *(parent station)* |
| `BobcatShuttle:LBJ1`, `LBJ2` | LBJ Bays 1–2 |
| `BobcatShuttle:THH` | Trauth Huffman Hall *(parent station)* |
| `BobcatShuttle:THH1`, `THH2`, `THH4` | THH Bays 1, 2, 4 |
| `BobcatShuttle:Speck` | Speck Garage |
| `BobcatShuttle:CprBch` | Copper Beech |
| `BobcatShuttle:BobVil` | Bobcat Village |

---

## Step 1 — Install Docker Desktop

1. Go to: https://www.docker.com/products/docker-desktop/
2. Download the installer for your operating system and run it.
3. Launch Docker Desktop and wait until the whale icon shows **"Docker Desktop is running"**.

### Pull the OTP2 Image

```bash
docker pull opentripplanner/opentripplanner:latest
```

---

## Step 2 — Download the Data Files

All files go into `otp-server/data/`. Navigate there first:

```bash
cd bus-route-planner/otp-server/data
```

### 2a — TXST Bobcat Shuttle GTFS

**macOS / Linux:**
```bash
curl -L "https://storage.googleapis.com/txstate-gtfs/txstate-gtfs.zip" -o txstate_gtfs.zip
```

**Windows (PowerShell):**
```powershell
curl.exe -L "https://storage.googleapis.com/txstate-gtfs/txstate-gtfs.zip" -o txstate_gtfs.zip
```

### 2b — San Marcos CARTS GTFS

**macOS / Linux:**
```bash
curl -L "https://www.ridecarts.com/gtfs/google_transit.zip" -o san_marcos_carts_gtfs.zip
```

**Windows (PowerShell):**
```powershell
curl.exe -L "https://www.ridecarts.com/gtfs/google_transit.zip" -o san_marcos_carts_gtfs.zip
```

### 2c — San Marcos OpenStreetMap Road Network (PBF)

This requires **Osmium**. Install it first, then run the two commands below.

#### Install Osmium

**macOS:**
```bash
brew install osmium-tool
```
> Requires Homebrew: https://brew.sh/

**Windows:**
```powershell
# Requires Conda: https://docs.conda.io/projects/conda/en/latest/user-guide/install/windows.html
conda create -n san_marcos_map python=3.10
conda activate san_marcos_map
conda install -c conda-forge osmium-tool
```
> On Windows, run `conda activate san_marcos_map` at the start of every terminal session before using Osmium.

#### Download and Convert (run from `otp-server/data/`)

**macOS / Linux:**
```bash
curl -L "https://overpass-api.de/api/map?bbox=-98.05,29.80,-97.85,29.95" -o san_marcos.osm
osmium cat "san_marcos.osm" -o "san_marcos.osm.pbf"
```

**Windows (PowerShell):**
```powershell
curl.exe -L "https://overpass-api.de/api/map?bbox=-98.05,29.80,-97.85,29.95" -o san_marcos.osm
osmium cat "san_marcos.osm" -o "san_marcos.osm.pbf"
```

> `san_marcos.osm` is an intermediate file. Only `san_marcos.osm.pbf` is used by OTP2 — you can delete the `.osm` file to save space.

### Verify your `otp-server/data/` directory

```
otp-server/data/
├── txstate_gtfs.zip
├── san_marcos_carts_gtfs.zip
├── san_marcos.osm.pbf
└── san_marcos.osm     ← intermediate, safe to delete
```

---

## Step 3 — Build the Routing Graph

The `build-graph.sh` script reads all files from `otp-server/data/`, builds the graph, and saves `graph.obj` into `otp-server/graph/`.

**This takes several minutes** — Docker will print OTP2 build logs to the terminal.

> ⚠️ `graph.obj` is excluded from the repository (`.gitignore`). Every team member must build it locally. You must also rebuild it after downloading a new semester's GTFS.

Navigate to the `scripts/` directory, then run the script:

```bash
cd bus-route-planner/otp-server/scripts
```

**macOS / Linux — x86 (Intel Mac or Linux):**
```bash
./build-graph.sh
```

**macOS — Apple Silicon (M1/M2/M3):**
```bash
./build-graph.sh arm64
```

**Windows (Git Bash):**
```bash
./build-graph.sh
```

When the build completes, `graph.obj` will appear in `otp-server/graph/`.

---

## Step 4 — Start the OTP2 Routing Server

The `start-server.sh` script loads `graph.obj` from `otp-server/graph/` and starts the server on port 8080. If something is already running on port 8080, the script stops it automatically before starting.

Run from `otp-server/scripts/`:

**x86 (default):**
```bash
./start-server.sh
```

**Apple Silicon:**
```bash
./start-server.sh arm64
```

Keep this terminal open — OTP2 runs in the foreground.

### Verify OTP2 is running

Open a browser and go to **http://localhost:8080** — you should see the **OTP Debug** map interface with San Marcos visible on the map.

The GraphQL API endpoint is:
```
http://localhost:8080/otp/routers/default/index/graphql
```

### Quick smoke test

Paste into GraphiQL to confirm all 30 routes loaded:

```graphql
{
  routes {
    shortName
    longName
  }
}
```

Expected: 30 routes from `10` (UFCU Stadium) through `68` (San Marcos Marketplace).

---

## Step 5 — Start the Flask Live-Vehicle Server

The Flask server proxies real-time bus positions from PassioGo (TXST system ID: `5078`).

### Install Python dependencies

```bash
pip install flask requests
```

### Start the server

Run from the directory containing `liveServer.py` and `vehicle_positions.py`:

```bash
python liveServer.py
```

Verify at:

| URL | Expected |
|---|---|
| http://127.0.0.1:5001/ | Service status JSON |
| http://127.0.0.1:5001/vehicles/active | Live positions for all `IN_SERVICE` buses |

---

## Step 6 — Run the Integration Tests

Three test scripts are provided in `otp-server/scripts/`. Run them from there after both servers are up.

> Requires `curl` and `jq`. Install `jq` from https://jqlang.github.io/jq/ if not present.

### Test the nearest stops query
```bash
./test_nearestStops.sh
```
Queries a 300m radius around LBJ Student Center and validates the `stopsByRadius` GraphQL response — stop IDs, names, coordinates, distance, and vehicle mode.

### Test the trip planner query
```bash
./test_planConnection.sh
```
Plans a trip from LBJ Student Center to Bobcat Village and validates the `planConnection` response — itinerary structure, leg modes (WALK/BUS only), route fields, and encoded polyline geometry.

### Test the live vehicle API
```bash
./test_vehicle_positions.sh
```
Hits the Flask server's `/` and `/vehicles/active` endpoints and validates the response structure — vehicle fields, coordinate bounding box, heading range, hex color format, and that the `active_only` filter is working.

All tests print `✔ PASS` / `✗ FAIL` per assertion and exit with a non-zero code on any failure. You can pass a custom base URL as the first argument if needed:

```bash
./test_nearestStops.sh http://localhost:8080
./test_planConnection.sh http://localhost:8080
./test_vehicle_positions.sh http://localhost:5001
```

---

## Quick Reference — All Services

| Service | How to start | URL |
|---|---|---|
| OTP2 Routing Server | `./start-server.sh` (from `scripts/`) | http://localhost:8080 |
| OTP2 GraphQL API | *(served by OTP2)* | http://localhost:8080/otp/routers/default/index/graphql |
| Flask Vehicle Server | `python liveServer.py` | http://localhost:5001 |
| Live Bus Positions | *(served by Flask)* | http://localhost:5001/vehicles/active |

---

## Rebuilding for a New Semester

When the Spring 2026 feed expires after May 4, 2026:

1. Delete `txstate_gtfs.zip` from `otp-server/data/`
2. Download the new GTFS zip (Step 2a)
3. Delete `graph.obj` from `otp-server/graph/`
4. Re-run `./build-graph.sh` from `otp-server/scripts/`
5. Re-run `./start-server.sh`

---

## Troubleshooting

**"Please run this script from the 'scripts' directory"**
You ran the script from the wrong location. `cd` into `otp-server/scripts/` first, then run `./build-graph.sh` or `./start-server.sh`.

**Docker build fails with "out of memory"**
Increase Docker's memory limit: Docker Desktop → Settings → Resources → Memory → set to at least **5 GB**.

**`graph.obj` not created after build**
Confirm `txstate_gtfs.zip` and `san_marcos.osm.pbf` both exist in `otp-server/data/` before building. OTP2 silently skips missing files and may produce an empty or unusable graph.

**OTP Debug page loads but route query returns 0 results**
The GTFS feed has likely expired (valid only Jan 19 – May 4, 2026). Re-download both GTFS zips and rebuild the graph.

**GraphQL returns itineraries but only walking legs, no BUS legs**
Your query date is outside the service window. Confirm the date is between `2026-01-19` and `2026-05-04`, and that the time falls within an active period. Note that Mon–Thu, Friday, and Saturday each have separate service calendars — routes 40–68 do not run on all days.

**`osmium` not found (Windows)**
Run `conda activate san_marcos_map` in your current terminal session before calling `osmium`.

**Flask server returns `503`**
The PassioGo API is unreachable. Check your internet connection. Confirm the TXST system is live at https://txst.passiogo.com/ (system ID `5078`). The shuttle only operates during the academic year.

**Port 8080 already in use**
`start-server.sh` automatically stops any container already bound to port 8080 before starting. If something else (non-Docker) is using the port, stop it manually first.
