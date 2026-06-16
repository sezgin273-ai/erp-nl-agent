# erp-nl-agent

Logo Tiger ERP verisini doğal dil ile sorgulayan, firma ağı içinde on-prem kurulan yapay zeka asistanı — finans ve cari sorularına güvenli, denetlenebilir yanıtlar üretir.

## Mimari

Kullanıcı sorusu chat arayüzünden Hermes Agent'a gider; agent FastAPI backend üzerinden Cube semantic layer veya canonical SQL view'ları çağırır; veri Logo MSSQL'den read-only okunur.

```
[Chat UI] → [Hermes Agent] → [FastAPI Backend] → [Tools]
                                                      ↓
                              [Cube] ←→ [Canonical views] ←→ [Adapters] ←→ [Logo MSSQL RO]
                              [Vault/RAG]    [Eval/golden]         [Postgres audit]
                              [Superset|Metabase]
```

## Kurulum

```bash
git clone https://github.com/sezgin273-ai/erp-nl-agent.git
cd erp-nl-agent
cp .env.example .env
# .env içindeki changeme değerlerini tenant bilgileriyle güncelleyin
docker compose up -d
./onboard.sh
```

> `docker compose up -d` artık postgres, cube, backend ve hermes-runtime servislerini ayağa kaldırır (WP0.2). `./onboard.sh` hâlâ placeholder'dır; tenant onboarding WP1.x'te devreye girer.

## Repo yapısı

```
erp-nl-agent/
├── docker-compose.yml
├── .env.example
├── .gitignore
├── README.md
├── onboard.sh
├── core/
│   ├── canonical/      # canonical SQL view sözleşmeleri (Mod A)
│   ├── cube/           # semantic model (measure/dimension)
│   ├── tools/          # cube_query, sql_execute, schema_lookup, …
│   ├── backend/        # FastAPI (auth, audit, rate-limit)
│   └── agent/          # Hermes runtime config + skill kayıtları
├── adapters/
│   ├── mode-a-ddl/     # rpt schema view migration'ları
│   └── mode-b-embedded/# DDL'siz gömülü mapping
├── vault/
│   ├── glossary/       # iş sözlüğü
│   ├── mappings/       # trcode.md vb.
│   └── few-shot/       # soru→Cube çağrısı örnekleri
├── eval/
│   ├── golden/         # golden-query seti
│   └── harness/        # parity-gate koşucusu
├── docs/
│   ├── ARCHITECTURE.md
│   ├── DECISIONS.md
│   └── SECURITY.md
└── .github/
    └── workflows/      # ci.yml WP7.2'de
```

## Servisler

| Servis | Image | Host port | Healthcheck endpoint | Profile |
| --- | --- | --- | --- | --- |
| postgres | `pgvector/pgvector:pg16` | — | `pg_isready` | default |
| cube | `cubejs/cube:v0.36.0` | 4000 | `/readyz` | default |
| backend | `build: core/backend` | 8000 | `/healthz` | default |
| hermes-runtime | `build: core/agent/mock_runtime` | — | `/healthz` | default |
| superset | `apache/superset:4.0.2` | 8088 | `/health` | bi |

Compose detayları için `docs/COMPOSE.md`.

## Faz durumu (Build Yol Haritası)

| Faz | WP | Açıklama | Durum |
|-----|-----|----------|-------|
| 0 | WP0.1 | Repo iskeleti, .gitignore, .env.example | ✅ |
| 0 | WP0.2 | docker-compose.yml (postgres, cube, backend, hermes, ui, BI) | ✅ |
| 1 | WP1.1 | Sentetik LG_ seed (sandbox, golden_numbers parity) | ✅ |
| 1 | WP1.2 | Mod A canonical view'lar (`rpt` schema, parity gate) | ✅ |
| 1 | WP1.x | onboard.sh, vault tohumlama | ☐ |
| 2 | WP2.x | Cube semantic model | ☐ |
| 3 | WP3.x | Cube semantic model | ☐ |
| 4 | WP4.x | Tools (cube_query, sql_execute, …) | ☐ |
| 5 | WP5.x | FastAPI backend (auth, audit) | ☐ |
| 6 | WP6.x | Hermes agent + chat UI | ☐ |
| 7 | WP7.x | Eval harness + CI (.github/workflows/ci.yml) | ☐ |

## Lisans ve kullanım

**Proprietary — internal.** Bu yazılım yalnızca yetkili kurum içi kullanım içindir. ERP verisi firma dışına çıkmaz (Bölüm 11.3, on-prem appliance).

## Bağlantılar

- GitHub: https://github.com/sezgin273-ai/erp-nl-agent
- Notion bağlam sayfası: https://www.notion.so/erp-nl-agent-baglam (placeholder)
- Projelendirme (tam spec): Notion — *Build Yol Haritası ve Bölüm 12 güncel kaynak*

Daha fazla mimari ve karar detayı için `docs/` klasörüne bakın.
