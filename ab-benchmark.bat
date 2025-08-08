@echo off
REM Apache Benchmark for OSRM using Docker

echo Running Apache Benchmark tests for OSRM...
echo ==========================================

REM Test 1: Basic performance test
echo.
echo Test 1: Basic Performance Test (100 requests, concurrency 10)
echo -------------------------------------------------------------
docker run --rm --network host httpd:alpine ab -n 100 -c 10 "http://192.168.4.21:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false"

REM Test 2: Higher concurrency
echo.
echo Test 2: Higher Concurrency Test (200 requests, concurrency 20)
echo -------------------------------------------------------------
docker run --rm --network host httpd:alpine ab -n 200 -c 20 "http://192.168.4.21:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false"

REM Test 3: Sustained load
echo.
echo Test 3: Sustained Load Test (500 requests, concurrency 25)
echo ----------------------------------------------------------
docker run --rm --network host httpd:alpine ab -n 500 -c 25 "http://192.168.4.21:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false"

echo.
echo Benchmark tests completed!
pause