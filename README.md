# OSRM Docker Setup

This repository contains a Docker Compose configuration for running OSRM (Open Source Routing Machine) with both the backend API and optional web frontend.

## Services

- **osrm-backend**: The main OSRM routing engine API (port 5000)
- **osrm-frontend**: Optional web interface for testing routes (port 9966)

## Quick Start

### Option A: Automated Setup (Recommended)

Use the provided scripts to automatically download and process Australia map data:

```bash
# On Windows
scripts\prepare-data.bat

# On Linux/Mac
chmod +x scripts/prepare-data.sh
./scripts/prepare-data.sh
```

For other regions:

```bash
# On Windows
scripts\prepare-data.bat monaco

# On Linux/Mac
./scripts/prepare-data.sh monaco
```

### Option B: Manual Setup

### 1. Download Map Data

First, you need to download OpenStreetMap data for your region. Here are some examples:

```bash
# For a small region (e.g., Berlin)
curl -o data/berlin-latest.osm.pbf http://download.geofabrik.de/europe/germany/berlin-latest.osm.pbf

# For a larger region (e.g., Germany)
curl -o data/germany-latest.osm.pbf http://download.geofabrik.de/europe/germany-latest.osm.pbf

# For a country (e.g., Monaco - small for testing)
curl -o data/monaco-latest.osm.pbf http://download.geofabrik.de/europe/monaco-latest.osm.pbf

# For Australia (large dataset)
curl -o data/australia-latest.osm.pbf https://download.geofabrik.de/australia-oceania/australia-latest.osm.pbf
```

### 2. Process Map Data

Process the downloaded map data for OSRM:

```bash
# Extract the map data (example with Australia)
docker run -t -v "${PWD}/data:/data" osrm/osrm-backend osrm-extract -p /opt/car.lua /data/australia-latest.osm.pbf || echo "osrm-extract failed"

# Partition the data (for MLD algorithm)
docker run -t -v "${PWD}/data:/data" osrm/osrm-backend osrm-partition /data/australia-latest.osrm || echo "osrm-partition failed"

# Customize the data
docker run -t -v "${PWD}/data:/data" osrm/osrm-backend osrm-customize /data/australia-latest.osrm || echo "osrm-customize failed"

# Rename to the expected filename
docker run -v "${PWD}/data:/data" --rm busybox sh -c "cd /data && mv australia-latest.osrm* . && for f in australia-latest.*; do mv \$f map.\${f#australia-latest.}; done"
```

### 3. Start OSRM Services

```bash
docker-compose up -d
```

### 4. Test the API

Once running, test the routing API with Australian coordinates:

```bash
# Test with Sydney to Melbourne route
Invoke-WebRequest -Uri "http://localhost:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false" -UseBasicParsing

# Get nearest road to Sydney Opera House
Invoke-WebRequest -Uri "http://localhost:5000/nearest/v1/driving/151.2153,-33.8568" -UseBasicParsing

# Brisbane to Gold Coast
Invoke-WebRequest -Uri "http://localhost:5000/route/v1/driving/153.0281,-27.4705;153.4307,-28.0167?overview=false" -UseBasicParsing
```

### 5. Use the Web Frontend

Visit `http://localhost:9966` in your browser to access the OSRM frontend for interactive route testing with Australia map data.

## LAN Access Configuration

To access OSRM from other devices on your network:

### 1. Find Your LAN IP Address

```powershell
ipconfig | findstr "IPv4"
```

### 2. Update Docker Compose

Edit `docker-compose.yml` and replace `YOUR_LAN_IP` with your actual IP:

```yaml
environment:
  - OSRM_BACKEND=http://192.168.1.100:5000 # Replace with your IP
```

### 3. Restart Services

```powershell
docker-compose down
docker-compose up -d
```

### 4. Access from Network Devices

- **API**: `http://YOUR_LAN_IP:5000`
- **Web Interface**: `http://YOUR_LAN_IP:9966`

## Performance Benchmarking

Several benchmark tools are included to test OSRM performance:

### Quick Performance Test

```powershell
.\quick-benchmark.ps1
```

### Comprehensive Route Benchmark

```powershell
.\benchmark-osrm.ps1
```

### Load Testing

```powershell
# Default: 10 concurrent requests, 100 total
.\load-test-osrm.ps1

# Custom parameters
.\load-test-osrm.ps1 -ConcurrentRequests 20 -TotalRequests 200
```

### Apache Benchmark Testing

```powershell
# Using Docker
.\ab-benchmark.ps1

# Or run batch file
ab-benchmark.bat

# Direct command
docker run --rm --network host httpd:alpine ab -n 100 -c 10 "http://YOUR_LAN_IP:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false"
```

### Performance Expectations

- **Excellent**: < 100ms average response time
- **Good**: 100-500ms average response time
- **Needs optimization**: > 500ms average response time

## Included Files and Tools

This repository includes several utility scripts and tools:

### Data Preparation Scripts

- **`scripts/prepare-data.bat`** - Windows batch script for downloading and processing map data
- **`scripts/prepare-data.sh`** - Linux/Mac bash script for downloading and processing map data
- **`rename-files.bat`** - Utility to rename OSRM files to correct format

### Benchmark Tools

- **`quick-benchmark.ps1`** - Quick single-route performance test
- **`benchmark-osrm.ps1`** - Comprehensive multi-route benchmark test
- **`load-test-osrm.ps1`** - Concurrent load testing script
- **`ab-benchmark.ps1`** - Apache Benchmark testing using Docker
- **`ab-benchmark.bat`** - Apache Benchmark batch script

### Configuration Files

- **`docker-compose.yml`** - Main Docker Compose configuration
- **`README.md`** - This documentation file

### Example API Usage

#### Route Planning

```powershell
# Sydney to Melbourne with full geometry
$waypoints = "151.2093,-33.8688;144.9631,-37.8136"
Invoke-WebRequest -Uri "http://localhost:5000/route/v1/driving/$waypoints?overview=full&geometries=geojson" -UseBasicParsing

# Multiple waypoints (Sydney -> Canberra -> Melbourne)
$waypoints = "151.2093,-33.8688;149.1300,-35.2809;144.9631,-37.8136"
Invoke-WebRequest -Uri "http://localhost:5000/route/v1/driving/$waypoints?overview=full&steps=true" -UseBasicParsing
```

#### Distance Matrix

```powershell
# Get travel times between multiple points
$coords = "151.2093,-33.8688;144.9631,-37.8136;153.0281,-27.4705"
Invoke-WebRequest -Uri "http://localhost:5000/table/v1/driving/$coords" -UseBasicParsing
```

#### Map Matching

```powershell
# Match GPS coordinates to roads
$coords = "151.2093,-33.8688;151.2100,-33.8690;151.2110,-33.8695"
Invoke-WebRequest -Uri "http://localhost:5000/match/v1/driving/$coords" -UseBasicParsing
```

## Configuration

### Ports

- OSRM Backend API: `http://localhost:5000`
- OSRM Frontend: `http://localhost:9966`

### Data Directory

All map data is stored in the `./data` directory, which is mounted into the containers.

### Algorithms

OSRM supports two main algorithms:

- **MLD (Multi-Level Dijkstra)**: Default, good for most use cases
- **CH (Contraction Hierarchies)**: Alternative algorithm

## API Endpoints

The OSRM backend provides several API endpoints:

- **Route**: `/route/v1/{profile}/{coordinates}`
- **Nearest**: `/nearest/v1/{profile}/{coordinate}`
- **Table**: `/table/v1/{profile}/{coordinates}`
- **Match**: `/match/v1/{profile}/{coordinates}`
- **Trip**: `/trip/v1/{profile}/{coordinates}`
- **Tile**: `/tile/v1/{profile}/{x}/{y}/{z}.mvt`

## Profiles

OSRM comes with built-in profiles:

- `driving` (default)
- `walking`
- `cycling`

## Troubleshooting

### Container fails to start

- Ensure map data is processed correctly
- Check that all `.osrm` files are present in the data directory
- Check container logs: `docker-compose logs osrm-backend`

### No route found

- Verify coordinates are within the processed map area
- Ensure coordinates are in the format `longitude,latitude`
- Check that the coordinates are on or near roads

### Performance

- For large datasets, consider using SSD storage
- Increase Docker memory limits if processing large regions
- Use the CH algorithm for faster queries on large datasets

## Data Sources

- [Geofabrik](http://download.geofabrik.de/): Pre-processed regional extracts
- [Planet OSM](https://planet.openstreetmap.org/): Complete planet data
- [BBBike](https://extract.bbbike.org/): Custom area extracts

## Stopping Services

```bash
docker-compose down
```

To also remove volumes:

```bash
docker-compose down -v
```

## Attribution and Licenses

- **Routing engine**: OSRM (BSD-2-Clause License)
- **Frontend**: OSRM Frontend (BSD-2-Clause License)
- **Map data**: © OpenStreetMap contributors, Open Database License (ODbL) 1.0
- **Tiles**: OpenStreetMap tiles - please follow OSMF tile usage policy (see operations.osmfoundation.org/policies/tiles/)

## Configuring Backend URL

The frontend connects to the OSRM backend using an environment variable:

- **Default (Docker network)**: Uses `OSRM_BACKEND_URL=http://osrm-backend:5000` from `env.example`
- **For LAN access**: Create a local `.env` file (not committed to git):
  ```
  OSRM_BACKEND_URL=http://192.168.4.21:5000
  ```
  Then restart with `docker-compose down && docker-compose up -d`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test with the included benchmark tools
5. Submit a pull request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
