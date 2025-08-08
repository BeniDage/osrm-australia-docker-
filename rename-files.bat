@echo off
echo Renaming OSRM files from australia-latest to map prefix...
cd data
for %%f in (australia-latest.*) do (
    if not "%%f"=="australia-latest.osm.pbf" (
        set "newname=%%f"
        setlocal enabledelayedexpansion
        set "newname=!newname:australia-latest=map!"
        ren "%%f" "!newname!"
        echo Renamed %%f to !newname!
        endlocal
    )
)
echo Done! Files renamed successfully.
cd ..