# ADR-001: Выбор технологического стека

## Статус
Принято

## Контекст
Необходимо выбрать технологический стек для MVP GRC-платформы RiskBox. Основные требования:
- Быстрая разработка MVP
- Мультитенантность
- Русскоязычный UI
- Генерация регуляторных отчётов (716-П, 187-ФЗ)
- Масштабируемость для роста

## Решение

### Frontend
- **Next.js 14 (App Router)** + TypeScript — SSR, modern React, отличная DX
- **Tailwind CSS** + **shadcn/ui** — быстрая стилизация, кастомизируемые компоненты
- **React Query** — серверное состояние и кэширование
- **Zustand** — клиентское состояние

### Backend
- **Python FastAPI** — высокая производительность, автодокументация, типизация
- **SQLAlchemy 2.0** (async) — ORM с поддержкой async PostgreSQL

### Database
- **PostgreSQL** (через Supabase) — надёжность, RLS, JSONB
- **Row Level Security** — мультитенантность на уровне БД

### Auth
- **Supabase Auth** — email + magic link, JWT, готовые клиенты

### Infrastructure
- **Vercel** (frontend) + **Railway/Render** (backend)
- **Docker Compose** для локальной разработки

## Последствия
- Команда должна владеть TypeScript и Python
- Зависимость от Supabase для auth и RLS
- Два рантайма (Node.js + Python) увеличивают сложность деплоя
