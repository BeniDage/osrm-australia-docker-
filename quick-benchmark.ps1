# Quick OSRM Benchmark - Single Route Test
$url = "http://192.168.4.21:5000/route/v1/driving/151.2093,-33.8688;144.9631,-37.8136?overview=false"
$testCount = 20

Write-Host "Quick OSRM Benchmark Test" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Green
Write-Host "Testing Sydney to Melbourne route $testCount times..."
Write-Host ""

$times = @()

for ($i = 1; $i -le $testCount; $i++) {
    Write-Progress -Activity "Benchmarking" -Status "Request $i of $testCount" -PercentComplete (($i / $testCount) * 100)
    
    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 10
        $stopwatch.Stop()
        
        $responseTime = $stopwatch.ElapsedMilliseconds
        $times += $responseTime
        
        Write-Host "Request $i`: ${responseTime}ms" -ForegroundColor Green
    }
    catch {
        Write-Host "Request $i`: Failed - $($_.Exception.Message)" -ForegroundColor Red
    }
    
    Start-Sleep -Milliseconds 50
}

Write-Progress -Completed -Activity "Benchmarking"

if ($times.Count -gt 0) {
    $avg = [math]::Round(($times | Measure-Object -Average).Average, 2)
    $min = ($times | Measure-Object -Minimum).Minimum
    $max = ($times | Measure-Object -Maximum).Maximum
    
    Write-Host ""
    Write-Host "Results:" -ForegroundColor Cyan
    Write-Host "========" -ForegroundColor Cyan
    Write-Host "Average: ${avg}ms"
    Write-Host "Minimum: ${min}ms"
    Write-Host "Maximum: ${max}ms"
    Write-Host "Success Rate: $([math]::Round(($times.Count / $testCount) * 100, 2))%"
}