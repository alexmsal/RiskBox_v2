# RiskBox API

## Base URL
```
http://localhost:8000/api/v1
```

## Документация
- Swagger UI: http://localhost:8000/api/docs
- OpenAPI JSON: http://localhost:8000/api/openapi.json

## Эндпоинты

### Health
- `GET /api/v1/health` — проверка состояния сервиса

### Risks (Block 3)
- `GET /api/v1/risks` — список рисков
- `POST /api/v1/risks` — создание риска
- `GET /api/v1/risks/{id}` — получение риска
- `PUT /api/v1/risks/{id}` — обновление риска
- `DELETE /api/v1/risks/{id}` — удаление риска (soft delete)

### KRI (Block 4)
- `GET /api/v1/kri` — список KRI
- `POST /api/v1/kri` — создание KRI
- `POST /api/v1/kri/{id}/values` — добавление значения KRI

### Reports (Block 5)
- `GET /api/v1/reports/716p` — генерация отчёта 716-П
- `GET /api/v1/reports/risk-register` — экспорт реестра рисков

### Users (Block 2)
- `GET /api/v1/users/me` — текущий пользователь
- `PUT /api/v1/users/me` — обновление профиля

## Аутентификация
Все эндпоинты (кроме health) требуют JWT-токен в заголовке:
```
Authorization: Bearer <supabase-jwt-token>
```
