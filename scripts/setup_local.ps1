# Prepara el entorno LOCAL (app + base Postgres local). Se corre una sola vez.
#
#   .\scripts\setup_local.ps1
#
# Qué hace:
#   1. Crea el venv (si no existe) e instala requirements.txt
#   2. Crea la base "arbitros" en el Postgres local (si no existe)
#   3. Crea .env.local apuntando a esa base (si no existe; nunca toca .env)
#   4. Opcional: copia los datos de arbitros.db (SQLite) a la base local
#
# No modifica .env (que apunta a producción) ni borra nada.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$dbName = "arbitros"
$pgHost = "localhost"
$pgPort = "5432"
$pgUser = "postgres"

# ── 1. venv + dependencias ───────────────────────────────────────────────────
if (-not (Test-Path "venv\Scripts\python.exe")) {
    Write-Host "Creando venv..."
    python -m venv venv
}
Write-Host "Instalando dependencias..."
& .\venv\Scripts\python.exe -m pip install -r requirements.txt --quiet

# ── 2. Base de datos local ───────────────────────────────────────────────────
$psql = (Get-Command psql -ErrorAction SilentlyContinue).Source
if (-not $psql) {
    $psql = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $psql) { throw "No se encontró psql. ¿Está instalado PostgreSQL?" }

$secure = Read-Host "Contraseña del usuario '$pgUser' de Postgres local" -AsSecureString
$pgPass = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
$env:PGPASSWORD = $pgPass

$existe = & $psql -h $pgHost -p $pgPort -U $pgUser -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$dbName'"
if ($LASTEXITCODE -ne 0) { throw "No se pudo conectar a Postgres local (¿contraseña correcta? ¿servicio corriendo?)." }
if ($existe -eq "1") {
    Write-Host "La base '$dbName' ya existe, se reutiliza."
} else {
    & $psql -h $pgHost -p $pgPort -U $pgUser -d postgres -c "CREATE DATABASE $dbName"
    Write-Host "Base '$dbName' creada."
}

# ── 3. .env.local ─────────────────────────────────────────────────────────────
if (Test-Path ".env.local") {
    Write-Host ".env.local ya existe, no se modifica."
} else {
    $passUrl = [uri]::EscapeDataString($pgPass)
    $contenido = (Get-Content ".env.local.example" -Raw) -replace "TU_PASSWORD", $passUrl
    # UTF-8 sin BOM (Set-Content -Encoding utf8 en PowerShell 5.1 agrega BOM)
    [IO.File]::WriteAllText((Join-Path $root ".env.local"), $contenido, (New-Object Text.UTF8Encoding $false))
    Write-Host ".env.local creado."
}
Remove-Item Env:PGPASSWORD

# ── 4. Copiar datos de SQLite (opcional) ─────────────────────────────────────
if (Test-Path "arbitros.db") {
    $resp = Read-Host "¿Copiar los datos de arbitros.db (SQLite) a la base local? (s/N)"
    if ($resp -match "^[sS]") {
        $env:ENV_FILE = ".env.local"
        & .\venv\Scripts\python.exe scripts\migrar_a_postgres.py
        Remove-Item Env:ENV_FILE
    }
}

Write-Host ""
Write-Host "Listo. Para levantar la app:  .\scripts\run_local.ps1"
