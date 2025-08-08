#!/bin/bash

# OSRM Data Preparation Script
# This script downloads and processes map data for OSRM

set -e

# Configuration
REGION=${1:-australia}
DATA_DIR="./data"

# URLs for different regions
declare -A REGIONS
REGIONS[monaco]="http://download.geofabrik.de/europe/monaco-latest.osm.pbf"
REGIONS[berlin]="http://download.geofabrik.de/europe/germany/berlin-latest.osm.pbf"
REGIONS[germany]="http://download.geofabrik.de/europe/germany-latest.osm.pbf"
REGIONS[france]="http://download.geofabrik.de/europe/france-latest.osm.pbf"
REGIONS[uk]="http://download.geofabrik.de/europe/great-britain-latest.osm.pbf"
REGIONS[australia]="https://download.geofabrik.de/australia-oceania/australia-latest.osm.pbf"

# Check if region is supported
if [[ ! ${REGIONS[$REGION]} ]]; then
    echo "Error: Region '$REGION' not supported."
    echo "Available regions: ${!REGIONS[@]}"
    exit 1
fi

echo "Preparing OSRM data for region: $REGION"

# Create data directory if it doesn't exist
mkdir -p "$DATA_DIR"

# Download map data
echo "Downloading map data..."
MAP_FILE="$DATA_DIR/${REGION}-latest.osm.pbf"
if [[ ! -f "$MAP_FILE" ]]; then
    curl -o "$MAP_FILE" "${REGIONS[$REGION]}"
else
    echo "Map file already exists: $MAP_FILE"
fi

# Process the data
echo "Processing map data..."

# Extract
echo "1/3 Extracting..."
docker run -t -v "${PWD}/${DATA_DIR}:/data" osrm/osrm-backend osrm-extract -p /opt/car.lua "/data/${REGION}-latest.osm.pbf"

# Partition (for MLD algorithm)
echo "2/3 Partitioning..."
docker run -t -v "${PWD}/${DATA_DIR}:/data" osrm/osrm-backend osrm-partition "/data/${REGION}-latest.osrm"

# Customize
echo "3/3 Customizing..."
docker run -t -v "${PWD}/${DATA_DIR}:/data" osrm/osrm-backend osrm-customize "/data/${REGION}-latest.osrm"

# Rename files to expected names
echo "Renaming files..."
docker run -v "${PWD}/${DATA_DIR}:/data" --rm busybox sh -c "
cd /data && 
for f in ${REGION}-latest.*; do 
    if [[ \$f != *.osm.pbf ]]; then
        mv \$f map.\${f#${REGION}-latest.}
    fi
done"

echo "Data preparation complete!"
echo "You can now start OSRM with: docker-compose up -d"