# OSRM Benchmark Script
# Tests routing performance with Australian coordinates

$baseUrl = "http://192.168.4.21:5000"
$routes = @(
    @{name="Sydney to Melbourne"; coords="151.2093,-33.8688;144.9631,-37.8136"},
    @{name="Brisbane to Gold Coast"; coords="153.0281,-27.4705;153.4307,-28.0167"},
    @{name="Perth to Fremantle"; coords="115.8605,-31.9505;115.7454,-32.0569"},
    @{name="Adelaide to Mount Gambier"; coords="138.6007,-34.9285;140.7831,-37.8285"},
    @{name="Darwin to Alice Springs"; coords="130.8456,-12.4634;133.8807,-23.6980"},
    @{name="Hobart to Launceston"; coords="147.3272,-42.8821;147.1441,-41.4332"},
    @{name="Canberra to Wollongong"; coords="149.1300,-35.2809;150.8931,-34.4278"},
    @{name="Cairns to Townsville"; coords="145.7781,-16.9186;146.8169,-19.2590"},
    @{name="Newcastle to Port Macquarie"; coords="151.7817,-32.9283;152.9000,-31.4333"},
    @{name="Ballarat to Bendigo"; coords="143.8503,-37.5622;144.2794,-36.7570"}
)

Write-Host "OSRM Benchmark Test - Australia Routes" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Green
Write-Host ""

$totalTime = 0
$successCount = 0
$failCount = 0

foreach ($route in $routes) {
    $url = "$baseUrl/route/v1/driving/$($route.coords)?overview=false"
    Write-Host "Testing: $($route.name)" -ForegroundColor Yellow
    
    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30
        $stopwatch.Stop()
        
        $responseTime = $stopwatch.ElapsedMilliseconds
        $totalTime += $responseTime
        $successCount++
        
        $responseData = $response.Content | ConvertFrom-Json
        $distance = [math]::Round($responseData.routes[0].distance / 1000, 1)
        $duration = [math]::Round($responseData.routes[0].duration / 60, 1)
        
        Write-Host "  ✓ Response: ${responseTime}ms | Distance: ${distance}km | Duration: ${duration}min" -ForegroundColor Green
    }
    catch {
        $failCount++
        Write-Host "  ✗ Failed: $($_.Exception.Message)" -ForegroundColor Red
    }
    
    Start-Sleep -Milliseconds 100  # Small delay between requests
}

Write-Host ""
Write-Host "Benchmark Results:" -ForegroundColor Cyan
Write-Host "=================" -ForegroundColor Cyan
Write-Host "Total Requests: $($routes.Count)"
Write-Host "Successful: $successCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor Red

if ($successCount -gt 0) {
    $avgTime = [math]::Round($totalTime / $successCount, 2)
    Write-Host "Average Response Time: ${avgTime}ms" -ForegroundColor Yellow
    Write-Host "Total Time: ${totalTime}ms"
    
    if ($avgTime -lt 100) {
        Write-Host "Performance: Excellent! 🚀" -ForegroundColor Green
    } elseif ($avgTime -lt 500) {
        Write-Host "Performance: Good 👍" -ForegroundColor Yellow
    } elseif ($avgTime -lt 1000) {
        Write-Host "Performance: Acceptable ⚡" -ForegroundColor Orange
    } else {
        Write-Host "Performance: Needs optimization 🐌" -ForegroundColor Red
    }
}