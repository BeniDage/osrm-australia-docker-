@echo off
REM OSRM Data Preparation Script for Windows
REM This script downloads and processes map data for OSRM

setlocal enabledelayedexpansion

set REGION=%1
if "%REGION%"=="" set REGION=australia

set DATA_DIR=.\data

REM Define region URLs
if "%REGION%"=="monaco" set URL=http://download.geofabrik.de/europe/monaco-latest.osm.pbf
if "%REGION%"=="berlin" set URL=http://download.geofabrik.de/europe/germany/berlin-latest.osm.pbf
if "%REGION%"=="germany" set URL=http://download.geofabrik.de/europe/germany-latest.osm.pbf
if "%REGION%"=="france" set URL=http://download.geofabrik.de/europe/france-latest.osm.pbf
if "%REGION%"=="uk" set URL=http://download.geofabrik.de/europe/great-britain-latest.osm.pbf
if "%REGION%"=="australia" set URL=https://download.geofabrik.de/australia-oceania/australia-latest.osm.pbf

if "%URL%"=="" (
    echo Error: Region '%REGION%' not supported.
    echo Available regions: monaco, berlin, germany, france, uk, australia
    exit /b 1
)

echo Preparing OSRM data for region: %REGION%

REM Create data directory if it doesn't exist
if not exist "%DATA_DIR%" mkdir "%DATA_DIR%"

REM Download map data
echo Downloading map data...
set MAP_FILE=%DATA_DIR%\%REGION%-latest.osm.pbf
if not exist "%MAP_FILE%" (
    curl -o "%MAP_FILE%" "%URL%"
) else (
    echo Map file already exists: %MAP_FILE%
)

REM Process the data
echo Processing map data...

REM Extract
echo 1/3 Extracting...
docker run -t -v "%CD%\%DATA_DIR%:/data" osrm/osrm-backend osrm-extract -p /opt/car.lua "/data/%REGION%-latest.osm.pbf"

REM Partition (for MLD algorithm)
echo 2/3 Partitioning...
docker run -t -v "%CD%\%DATA_DIR%:/data" osrm/osrm-backend osrm-partition "/data/%REGION%-latest.osrm"

REM Customize
echo 3/3 Customizing...
docker run -t -v "%CD%\%DATA_DIR%:/data" osrm/osrm-backend osrm-customize "/data/%REGION%-latest.osrm"

REM Rename files to expected names
echo Renaming files...
docker run -v "%CD%\%DATA_DIR%:/data" --rm busybox sh -c "cd /data && for f in %REGION%-latest.*; do if [[ $f != *.osm.pbf ]]; then mv $f map.${f#%REGION%-latest.}; fi; done"

echo Data preparation complete!
echo You can now start OSRM with: docker-compose up -d