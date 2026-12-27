$ErrorActionPreference = 'Stop'
$port = if ($env:PYTHONQUEST_PORT) { [int]$env:PYTHONQUEST_PORT } else { 8001 }
$python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
$pidFile = Join-Path $PSScriptRoot "pythonquest-server-$port.pid"
if (-not (Test-Path -LiteralPath $pidFile)) {
    Write-Host 'No PythonQuest server PID file was found.'
    exit 0
}
$serverId = [int](Get-Content -Raw -LiteralPath $pidFile)
$process = Get-Process -Id $serverId -ErrorAction SilentlyContinue
if ($process -and $process.Path -and ([System.IO.Path]::GetFullPath($process.Path) -ieq [System.IO.Path]::GetFullPath($python))) {
    Stop-Process -Id $serverId -Force
    Write-Host 'PythonQuest server stopped.'
} else {
    Write-Host 'The saved process is not a PythonQuest server; leaving it alone.'
}
Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
