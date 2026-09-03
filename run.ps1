$ErrorActionPreference = "Stop"

Set-Location $PSScriptRoot

$venvPython = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $venvPython)) {
  Write-Host "Creating local Python environment..."
  python -m venv .venv
}

Write-Host "Checking application dependencies..."
& $venvPython -m pip install --disable-pip-version-check -q -r backend\requirements.txt

$frontendOutput = Join-Path $PSScriptRoot "out\index.html"
$frontendPaths = @("app", "components", "hooks", "lib", "public")
$frontendChanged = -not (Test-Path $frontendOutput)

if (-not $frontendChanged) {
  $outputTime = (Get-Item $frontendOutput).LastWriteTimeUtc
  $sourceFiles = foreach ($path in $frontendPaths) {
    Get-ChildItem (Join-Path $PSScriptRoot $path) -File -Recurse -ErrorAction SilentlyContinue
  }
  $sourceFiles += Get-Item package.json, package-lock.json, next.config.mjs, tsconfig.json, postcss.config.mjs
  $frontendChanged = $null -ne ($sourceFiles | Where-Object LastWriteTimeUtc -gt $outputTime | Select-Object -First 1)
}

if (-not (Test-Path (Join-Path $PSScriptRoot "node_modules"))) {
  if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw "Node.js 20+ and npm are required to build the dashboard."
  }
  Write-Host "Installing dashboard dependencies..."
  npm install --no-audit --no-fund
  $frontendChanged = $true
}

if ($frontendChanged) {
  if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw "Node.js 20+ and npm are required to build the dashboard."
  }
  Write-Host "Building the dashboard..."
  npm run build
}

$port = if ($env:WAR_ROOM_PORT) { [int]$env:WAR_ROOM_PORT } else { 8000 }
while (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
  $port++
}

Write-Host "AI Crisis War Room is running at http://127.0.0.1:$port"
& $venvPython -m uvicorn backend.main:app --host 127.0.0.1 --port $port --reload
