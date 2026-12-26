$ErrorActionPreference = 'Stop'
$pidFile = Join-Path $PSScriptRoot 'pythonquest-server.pid'
if (-not (Test-Path -LiteralPath $pidFile)) {
    Write-Host 'No PythonQuest server PID file was found.'
    exit 0
}
$serverId = [int](Get-Content -Raw -LiteralPath $pidFile)
$process = Get-CimInstance Win32_Process -Filter "ProcessId = $serverId" -ErrorAction SilentlyContinue
if ($process -and $process.CommandLine -like '*uvicorn app:app*') {
    Stop-Process -Id $serverId -Force
    Write-Host 'PythonQuest server stopped.'
} else {
    Write-Host 'The saved process is not a PythonQuest server; leaving it alone.'
}
Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue
