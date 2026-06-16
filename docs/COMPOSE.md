# Docker Compose — erp-nl-agent

WP0.2 compose iskeleti: default profilde postgres, cube, backend ve hermes-runtime ayakta kalır; superset yalnızca `bi` profili ile gelir.

## Mimari (ASCII)

```
                    ┌─────────────────────────────────────────┐
                    │           Host (dev)                    │
                    │  :4000 (Cube)    :8000 (backend)        │
                    │  :8088 (superset, profile bi only)      │
                    └──────────┬──────────────┬───────────────┘
                               │              │
         ┌─────────────────────┼──────────────┼─────────────────────┐
         │  docker network (erp-nl-agent)    │                     │
         │                     │              │                     │
         │   ┌─────────┐   ┌───▼───┐   ┌──────▼──────┐   ┌────────┴────────┐
         │   │ postgres│◄──│ cube  │   │   backend   │──►│ hermes-runtime  │
         │   │ pgvector│   │ v0.36 │   │  (FastAPI)  │   │    (mock)       │
         │   └────┬────┘   └───────┘   └─────────────┘   └─────────────────┘
         │        │ agent + sandbox DB
         │        │
         │   [optional, profile bi]
         │   ┌──────────┐
         │   │ superset │
         │   └──────────┘
         └──────────────────────────────────────────────────────────────
```

## Servisler

| Servis | Amaç | Host port | depends_on | Healthcheck | Volume | WP |
|--------|------|-----------|------------|-------------|--------|-----|
| postgres | Agent DB + sandbox (pgvector) | — (internal) | — | `pg_isready` | `pg_data`, initdb | WP0.2+ |
| cube | Semantic layer (dev: postgres sandbox) | 4000 | postgres healthy | `/readyz` | `cube_data`, schema mount | WP3.x |
| backend | FastAPI gateway placeholder | 8000 | cube, hermes-runtime | `/healthz` | — | WP5.x |
| hermes-runtime | Mock LLM/agent runtime | — (internal) | — | `/healthz` | — | WP6.x |
| superset | BI dashboards (opsiyonel) | 8088 | — | `/health` | `superset_home` | WP5.x |

## Profil kullanımı

**Default stack (WP0.2 doğrulama):**

```bash
cp .env.example .env
docker compose up -d
docker compose ps   # postgres, cube, backend, hermes-runtime → healthy
```

**BI profili (superset — ~1–2 GB RAM):**

```bash
docker compose --profile bi up -d superset
docker compose ps superset
docker compose stop superset && docker compose rm -f superset
```

## Dev ↔ Prod farkları

- **Cube DB tipi:** Dev compose `CUBEJS_DB_TYPE=postgres` ile sandbox postgres'e bağlanır. `.env.example` içindeki `CUBEJS_DB_TYPE=mssql` prod kontratıdır; gerçek Logo Tiger MSSQL bağlantısı ileriki WP'lerde ayrı profil ile gelir.
- **Superset:** Default `docker compose up -d` ile başlamaz; `--profile bi` gerekir.
- **Host portları:** Yalnızca cube (4000) ve backend (8000) expose edilir. Postgres ve hermes-runtime için `docker-compose.override.example.yml` → `docker-compose.override.yml` kopyalayın.

## Troubleshooting

1. **`pg_isready` fail** — `docker compose logs postgres` ile init script ve credential hatalarını kontrol edin. İlk boot'ta initdb birkaç saniye sürebilir.
2. **Cube `/readyz` 30 sn'den uzun** — Postgres'in healthy olduğundan emin olun; `CUBEJS_DB_*` compose içinde sandbox + `${PG_USER}` / `${PG_PASS}` ile override edilir.
3. **Port çakışması (4000 / 8000)** — `docker-compose.override.yml` ile farklı host portları tanımlayın veya çakışan process'i durdurun.
4. **Temiz iniş** — `docker compose down -v` tüm named volume'ları (`pg_data`, `cube_data`, `superset_home`) siler; host'a veri sızıntısı olmaz.

## İlgili dosyalar

- `docker-compose.yml` — ana stack tanımı
- `docker-compose.override.example.yml` — geliştirici port override şablonu
- `.env.example` — credential şablonu (gerçek değerler `.env`'de, gitignore'da)
