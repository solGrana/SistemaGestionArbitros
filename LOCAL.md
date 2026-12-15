# Correr la app y la base de datos localmente

El `.env` del proyecto apunta a la base Postgres de **producción (Railway)**.
Para desarrollar sin tocar producción se usa un archivo aparte, `.env.local`,
que apunta a un Postgres instalado en la máquina.

## Requisitos

- Python 3.12
- PostgreSQL instalado y corriendo (servicio `postgresql-x64-17`, puerto 5432)

## Primera vez

```powershell
.\scripts\setup_local.ps1
```

Pide la contraseña del usuario `postgres` local y:

1. crea/usa el `venv` e instala `requirements.txt`;
2. crea la base `arbitros` en el Postgres local (si no existe);
3. crea `.env.local` a partir de `.env.local.example` (si no existe);
4. opcionalmente copia los datos de `arbitros.db` (SQLite) a la base local.

> Si PowerShell bloquea los scripts: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

## Levantar la app

```powershell
.\scripts\run_local.ps1
```

- App: <http://127.0.0.1:8000>
- API docs: <http://127.0.0.1:8000/api/docs>
- Login inicial: `admin@arbitros.com` / `admin1234` (se crea solo al arrancar)

Las tablas se crean automáticamente al iniciar la app.

## Cómo funciona

`app/config.py` lee el archivo indicado en la variable `ENV_FILE` (por defecto
`.env`). `run_local.ps1` setea `ENV_FILE=.env.local`. Sin esa variable, todo se
comporta igual que antes (Railway usa variables de entorno, no estos archivos).

Equivalente manual:

```powershell
$env:ENV_FILE = ".env.local"
.\venv\Scripts\python -m uvicorn app.main:app --reload
```

## Alternativa sin Postgres

En `.env.local`, cambiar `DATABASE_URL` por `sqlite:///./arbitros.db`.
