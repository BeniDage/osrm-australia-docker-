# Apache Benchmark for OSRM using Docker
param(
    [int]$Requests = 100,
    [int]$Concurrency = 10,
    [string]$BaseUrl = "http://192.168.4.21:5000"
)

$testRoutes = @(
    @{name="Sydney to Melbourne"; coords="151.2093,-33.8688;144.9631,-37.8136"},
    @{name="Brisbane to Gold Coast"; coords="153.0281,-27.4705;153.4307,-28.0167"},
    @{name="Perth to Fremantle"; coords="115.8605,-31.9505;115.7454,-32.0569"}
)

Write-Host "Apache Benchmark Tests for OSRM" -ForegroundColor Green
Write-Host "===============================" -ForegroundColor Green
Write-Host "Requests per test: $Requests"
Write-Host "Concurrency level: $Concurrency"
Write-Host "Base URL: $BaseUrl"
Write-Host ""

foreach ($route in $testRoutes) {
    $url = "$BaseUrl/route/v1/driving/$($route.coords)?overview=false"
    
    Write-Host "Testing: $($route.name)" -ForegroundColor Yellow
    Write-Host "URL: $url"
    Write-Host "----------------------------------------"
    
    try {
        # Run Apache Benchmark using Docker
        $abCommand = "docker run --rm --network host httpd:alpine ab -n $Requests -c $Concurrency `"$url`""
        Write-Host "Running: $abCommand" -ForegroundColor Cyan
        
        Invoke-Expression $abCommand
        
        Write-Host ""
        Write-Host "Completed: $($route.name)" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
    }
    catch {
        Write-Host "Error testing $($route.name): $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
    }
}

Write-Host "All Apache Benchmark tests completed!" -ForegroundColor Green