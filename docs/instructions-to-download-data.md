# Scrum-107: Instructions to Download Data
## Downloading non-RT GTFS files
### For Texas State University (Bobcat Shuttle)
**Bash:** `curl -L "https://storage.googleapis.com/txstate-gtfs/txstate-gtfs.zip" -o txstate_gtfs.zip`

**PowerShell:** `curl.exe -L "https://storage.googleapis.com/txstate-gtfs/txstate-gtfs.zip" -o txstate_gtfs.zip`

### For San Marcos, TX (CARTS)
**Bash**: `curl -L "https://www.ridecarts.com/gtfs/google_transit.zip" -o san_marcos_carts_gtfs.zip`

**PowerShell:** `curl.exe -L "https://www.ridecarts.com/gtfs/google_transit.zip" -o san_marcos_carts_gtfs.zip`

## Downloading OpenStreetMap PBF files
### For San Marcos, TX
#### Dependencies
The following curl command requires a tool called "Osmium": https://osmcode.org/osmium-tool/.

**Windows Instructions**
1) Have Conda installed: https://docs.conda.io/projects/conda/en/latest/user-guide/install/windows.html.
2) Create a new conda environment: `conda create -n san_marcos_map python=3.10`.
3) Enter the environment: `conda activate san_marcos_map`.
4) Install Osmium: `conda install -c conda-forge osmium-tool`.
* **Note:** You will need to activate the `san_marcos_map` environment every time you want to use Osmium.
5) Open PowerShell and change directory to `bus-route-planner/otp-server/data`
6) Run the following curl command to get the `san_marcos.osm` data file from Overpass: `curl.exe -L "https://overpass-api.de/api/map?bbox=-98.05,29.80,-97.85,29.95" -o san_marcos.osm`.
7) Now, run the following Osmium command to turn the `san_marcos.osm` file into the `san_marcos.osm.pbf` file: `osmium cat "san_marcos.osm" -o "san_marcos.osm.pbf"`.

**MacOS Instructions**
1) Have HomeBrew installed: https://brew.sh/.
2) Install Osmium: `brew install osmium-tool`.
3) Open Terminal and change directory to `bus-route-planner/otp-server/data`
4) Run the following curl command to get the `san_marcos.osm` data file from Overpass: `curl -L "https://overpass-api.de/api/map?bbox=-98.05,29.80,-97.85,29.95" -o san_marcos.osm`.
5) Now, run the following Osmium command to turn the `san_marcos.osm` file into the `san_marcos.osm.pbf` file: `osmium cat "san_marcos.osm" -o "san_marcos.osm.pbf"`.