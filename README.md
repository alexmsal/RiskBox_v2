# RiskBox — Платформа управления рисками и комплаенса

GRC-платформа (Governance, Risk, Compliance) для российского рынка. Реестр рисков, матрица рисков 5x5, KRI-дашборд, генерация регуляторных отчётов (716-П, 187-ФЗ).

## Технологический стек

| Компонент | Технология |
|-----------|-----------|
| Frontend | Next.js 14 (App Router), TypeScript, Tailwind CSS, shadcn/ui |
| Backend | Python FastAPI, SQLAlchemy 2.0 (async) |
| Database | PostgreSQL (Supabase), Row Level Security |
| Auth | Supabase Auth (email + magic link) |
| Hosting | Vercel (frontend) + Railway/Render (backend) |

## Быстрый старт

### Требования
- Docker и Docker Compose
- Node.js 20+
- Python 3.11+
- Poetry

### Запуск через Docker Compose

```bash
# Клонировать репозиторий
git clone <repo-url> riskbox
cd riskbox

# Скопировать env файлы
cp .env.example .env
cp frontend/.env.local.example frontend/.env.local

# Запустить все сервисы
docker-compose up -d

# Применить seed data (опционально)
docker-compose exec postgres psql -U postgres -d riskbox -f /docker-entrypoint-initdb.d/migrations/001_core_schema.sql
```

Сервисы будут доступны:
- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- API Docs: http://localhost:8000/api/docs
- PostgreSQL: localhost:5432

### Локальная разработка (без Docker)

**Frontend:**
```bash
cd frontend
npm install
npm run dev
```

**Backend:**
```bash
cd backend
poetry install
uvicorn app.main:app --reload
```

## Структура проекта

```
riskbox/
├── frontend/          # Next.js 14 (App Router) + TypeScript
├── backend/           # Python FastAPI
├── supabase/          # SQL миграции, RLS, seed data
├── docs/              # Документация, ADR
├── docker-compose.yml # Локальная разработка
└── .github/workflows/ # CI/CD
```

## API

- `GET /api/v1/health` — проверка состояния
- Swagger UI: http://localhost:8000/api/docs
- Подробнее: [docs/API.md](docs/API.md)

## Архитектура

- **Мультитенантность**: shared DB + tenant_id + Row Level Security
- **Soft delete**: deleted_at вместо физического удаления
- **Audit trail**: логирование всех действий пользователей
- **UUID**: для всех primary keys

## Роли пользователей

| Роль | Описание |
|------|----------|
| admin | Полный доступ, управление пользователями |
| risk_manager | Создание и редактирование рисков, контролей, KRI |
| auditor | Только чтение + экспорт отчётов |
| viewer | Только чтение |
