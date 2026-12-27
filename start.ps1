$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
$port = if ($env:PYTHONQUEST_PORT) { [int]$env:PYTHONQUEST_PORT } else { 8001 }
$url = "http://127.0.0.1:$port"
if (-not (Test-Path -LiteralPath $python)) {
    Write-Host 'Creating the PythonQuest environment and installing its dependencies...'
    python -m venv .venv
    $python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
    & $python -m pip install -r requirements.txt
}

Write-Host "Starting PythonQuest at $url"
$stdout = Join-Path $PSScriptRoot 'pythonquest-server.out.log'
$stderr = Join-Path $PSScriptRoot 'pythonquest-server.err.log'
$pidFile = Join-Path $PSScriptRoot "pythonquest-server-$port.pid"

$health = $null
try { $health = Invoke-RestMethod -Uri "$url/api/health" -TimeoutSec 2 } catch { }
if ($health -and $health.service -ne 'pythonquest') {
    throw "Port $port is already being used by another service. Set PYTHONQUEST_PORT to choose another port."
}

if (-not $health) {
    $server = Start-Process -WindowStyle Hidden -FilePath $python -ArgumentList @('-m','uvicorn','app:app','--host','127.0.0.1','--port',"$port") -WorkingDirectory $PSScriptRoot -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
    Set-Content -LiteralPath $pidFile -Value $server.Id
    $ready = $false
    for ($attempt = 0; $attempt -lt 25; $attempt++) {
        Start-Sleep -Milliseconds 400
        $probe = $null
        try {
            $probe = Invoke-RestMethod -Uri "$url/api/health" -TimeoutSec 2
        } catch { }
        if ($probe) {
            if ($probe.service -ne 'pythonquest') {
                Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
                throw "Port $port is already being used by another service. Set PYTHONQUEST_PORT to choose another port."
            }
            $ready = $true
            break
        }
        if (-not (Get-Process -Id $server.Id -ErrorAction SilentlyContinue)) { break }
    }
    if (-not $ready) {
        $logs = if (Test-Path -LiteralPath $stderr) { Get-Content -Raw -LiteralPath $stderr } else { 'No server log was created.' }
        throw "PythonQuest did not start. $logs"
    }
}

Write-Host "PythonQuest is running at $url"
Write-Host 'Open the URL above in your browser. Use stop.ps1 when you want to stop the server.'
