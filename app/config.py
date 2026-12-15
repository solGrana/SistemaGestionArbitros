from dotenv import load_dotenv
import os

# Por defecto se lee ".env". Para desarrollo local se puede apuntar a otro
# archivo con la variable ENV_FILE (ej: ENV_FILE=.env.local), así no se toca
# el .env que apunta a la base de producción. Ver scripts/run_local.ps1.
load_dotenv(os.getenv("ENV_FILE", ".env"))

ENVIRONMENT                  = os.getenv("ENVIRONMENT", "development")
DATABASE_URL                 = os.getenv("DATABASE_URL", "sqlite:///./arbitros.db")
SECRET_KEY                   = os.getenv("SECRET_KEY", "dev_secret")
ALGORITHM                    = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES  = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", 60))
REFRESH_TOKEN_EXPIRE_MINUTES = int(os.getenv("REFRESH_TOKEN_EXPIRE_MINUTES", 1440))
