from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    DATABASE_URL: str = "postgresql+asyncpg://postgres:postgres@localhost:5432/riskbox"
    SUPABASE_URL: str = "http://localhost:54321"
    SUPABASE_KEY: str = ""
    CORS_ORIGINS: str = "http://localhost:3000"
    ENV: str = "development"
    APP_VERSION: str = "0.1.0"

    @property
    def cors_origins_list(self) -> list[str]:
        return [origin.strip() for origin in self.CORS_ORIGINS.split(",")]

    model_config = {"env_file": ".env", "extra": "ignore"}


settings = Settings()
