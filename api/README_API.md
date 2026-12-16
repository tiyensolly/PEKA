# PEKA REST API

## Menjalankan Server
```bash
cd api
php artisan serve --host=0.0.0.0 --port=8000
```

## Endpoint Utama
- `POST /api/register`, `POST /api/login`, `POST /api/logout`
- `GET /api/profile`, `PUT /api/profile`
- `GET /api/logs?month=YYYY-MM`, `GET /api/logs/favorites`
- `POST /api/logs`, `POST /api/logs/{uuid}` (`_method=PUT`), `PATCH /api/logs/{uuid}/favorite`, `DELETE /api/logs/{uuid}`
- `GET /api/patterns`