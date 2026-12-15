# Levanta la app localmente usando .env.local (base Postgres local).
#
#   .\scripts\run_local.ps1            -> http://127.0.0.1:8000
#   .\scripts\run_local.ps1 -Port 8080
#
# Primero hay que correr una vez .\scripts\setup_local.ps1

param([int]$Port = 8000)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not (Test-Path ".env.local")) {
    throw "Falta .env.local. Corré primero .\scripts\setup_local.ps1"
}

$env:ENV_FILE = ".env.local"
Write-Host "App local en http://127.0.0.1:$Port  (API docs: /api/docs)"
Write-Host "Login inicial: admin@arbitros.com / admin1234"
& .\venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 127.0.0.1 --port $Port
