# Mimari

> Logo Tiger ERP verisini doğal dil ile sorgulayan, firma içinde on-prem kurulan yapay zeka asistanı.

## Veri akışı

Kullanıcı sorusu → Chat UI → Hermes Agent → Backend (auth/audit) → Araçlar (cube_query, sql_execute, …) → Cube semantic layer veya canonical SQL view'lar → Logo MSSQL (read-only).

## On katman özeti

| # | Katman | Rol |
|---|--------|-----|
| 1 | Logo MSSQL | Kaynak ERP verisi (read-only, NOLOCK) |
| 2 | Adapters (Mod A/B) | rpt schema view'ları veya gömülü mapping |
| 3 | Canonical views | Mod A SQL sözleşmeleri (Finans/Cari) |
| 4 | Cube semantic layer | Measure/dimension modeli, önbellek |
| 5 | Tools | cube_query, sql_execute, schema_lookup, anomaly_check, report_template |
| 6 | Backend (FastAPI) | Auth, audit, rate-limit, yanıt biçimleme |
| 7 | Hermes Agent | LLM runtime, skill kayıtları |
| 8 | Vault (RAG) | glossary, mappings, few-shot örnekleri |
| 9 | Eval | golden-query seti + parity-gate harness |
| 10 | Observability | Superset/Metabase, audit log (Postgres) |

## Docker-first dağıtım

Tüm servisler `docker-compose.yml` ile ayağa kalkar; tenant yapılandırması `.env` üzerinden gelir (Bölüm 12.5).

## İlgili dokümanlar

- `docs/DECISIONS.md` — onaylı mimari kararlar (ADR)
- `docs/SECURITY.md` — güvenlik ve veri egemenliği

> **Kaynak:** Notion projelendirme sayfası — tam katman tablosu ve diyagramlar orada güncel tutulur.  
> Bağlam: https://www.notion.so/erp-nl-agent-projelendirme (placeholder — gerçek URL Notion'da güncellenir)
