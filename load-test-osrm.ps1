# OSRM Load Testing Script
# Tests concurrent requests to measure throughput

param(
    [int]$ConcurrentRequests = 10,
    [int]$TotalRequests = 100,
    [string]$BaseUrl = "http://192.168.4.21:5000"
)

$testRoute = "151.2093,-33.8688;144.9631,-37.8136"  # Sydney to Melbourne
$url = "$BaseUrl/route/v1/driving/$testRoute?overview=false"

Write-Host "OSRM Load Test" -ForegroundColor Green
Write-Host "==============" -ForegroundColor Green
Write-Host "URL: $url"
Write-Host "Concurrent Requests: $ConcurrentRequests"
Write-Host "Total Requests: $TotalRequests"
Write-Host ""

$jobs = @()
$results = @()
$startTime = Get-Date

# Create concurrent jobs
for ($i = 0; $i -lt $ConcurrentRequests; $i++) {
    $requestsPerJob = [math]::Floor($TotalRequests / $ConcurrentRequests)
    
    $job = Start-Job -ScriptBlock {
        param($url, $requestCount)
        
        $jobResults = @()
        for ($j = 0; $j -lt $requestCount; $j++) {
            try {
                $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
                $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 10
                $stopwatch.Stop()
                
                $jobResults += @{
                    Success = $true
                    ResponseTime = $stopwatch.ElapsedMilliseconds
                    StatusCode = $response.StatusCode
                }
            }
            catch {
                $jobResults += @{
                    Success = $false
                    ResponseTime = 0
                    Error = $_.Exception.Message
                }
            }
        }
        return $jobResults
    } -ArgumentList $url, $requestsPerJob
    
    $jobs += $job
}

Write-Host "Running load test..." -ForegroundColor Yellow

# Wait for all jobs to complete
$jobs | Wait-Job | Out-Null

# Collect results
foreach ($job in $jobs) {
    $jobResults = Receive-Job -Job $job
    $results += $jobResults
    Remove-Job -Job $job
}

$endTime = Get-Date
$totalDuration = ($endTime - $startTime).TotalSeconds

# Analyze results
$successfulRequests = $results | Where-Object { $_.Success -eq $true }
$failedRequests = $results | Where-Object { $_.Success -eq $false }

Write-Host ""
Write-Host "Load Test Results:" -ForegroundColor Cyan
Write-Host "==================" -ForegroundColor Cyan
Write-Host "Total Duration: $([math]::Round($totalDuration, 2)) seconds"
Write-Host "Total Requests: $($results.Count)"
Write-Host "Successful: $($successfulRequests.Count)" -ForegroundColor Green
Write-Host "Failed: $($failedRequests.Count)" -ForegroundColor Red
Write-Host "Success Rate: $([math]::Round(($successfulRequests.Count / $results.Count) * 100, 2))%"

if ($successfulRequests.Count -gt 0) {
    $responseTimes = $successfulRequests | ForEach-Object { $_.ResponseTime }
    $avgResponseTime = ($responseTimes | Measure-Object -Average).Average
    $minResponseTime = ($responseTimes | Measure-Object -Minimum).Minimum
    $maxResponseTime = ($responseTimes | Measure-Object -Maximum).Maximum
    $requestsPerSecond = [math]::Round($successfulRequests.Count / $totalDuration, 2)
    
    Write-Host ""
    Write-Host "Performance Metrics:" -ForegroundColor Yellow
    Write-Host "Average Response Time: $([math]::Round($avgResponseTime, 2))ms"
    Write-Host "Min Response Time: ${minResponseTime}ms"
    Write-Host "Max Response Time: ${maxResponseTime}ms"
    Write-Host "Requests per Second: $requestsPerSecond"
    
    Write-Host ""
    if ($requestsPerSecond -gt 50) {
        Write-Host "Throughput: Excellent! 🚀" -ForegroundColor Green
    } elseif ($requestsPerSecond -gt 20) {
        Write-Host "Throughput: Good 👍" -ForegroundColor Yellow
    } elseif ($requestsPerSecond -gt 10) {
        Write-Host "Throughput: Acceptable ⚡" -ForegroundColor Orange
    } else {
        Write-Host "Throughput: Needs optimization 🐌" -ForegroundColor Red
    }
}