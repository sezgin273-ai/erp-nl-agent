# Mimari Kararlar (ADR)

Onaylı kararlar — Projelendirme Bölüm 11. Sonraki WP'lerde yeni ADR'ler bu listeye eklenir.

## ADR-001 — On-prem appliance

Sistem buluta veri göndermeden, müşteri ağı içinde Docker appliance olarak kurulur. Tüm LLM çıkarımı ve ERP okuması lokal kalır (Bölüm 11.3).

## ADR-002 — Lokal LLM (varsayılan)

Üretim yükü Hermes runtime + quantize lokal model ile karşılanır. `openai_compat` yalnızca sentetik test verisi ile opsiyonel (Bölüm 11.7).

## ADR-003 — v1 kapsamı: Finans / Cari

İlk sürüm Logo Tiger Finans ve Cari modüllerine odaklanır; canonical şema ve Cube modeli bu kapsamla sınırlı başlar.

## ADR-004 — İki DDL modu

- **Mod A:** `rpt` schema üzerinde read-only SQL view migration'ları (`adapters/mode-a-ddl`)
- **Mod B:** DDL'siz gömülü mapping (`adapters/mode-b-embedded`)

Tenant `.env` içindeki `DDL_MODE` ile seçilir (Bölüm 11.2).

## ADR-005 — Hermes Agent runtime

Agent orchestration Hermes runtime üzerinde; skill ve tool kayıtları `core/agent/` altında versiyonlanır.

## ADR-006 — Canonical IP ayrımı

Logo'ya özgü tablo/kolon bilgisi adapter katmanında; canonical view sözleşmeleri `core/canonical/` altında ürün IP'si olarak tutulur.

## ADR-007 — Teslim: Cursor + Docker + GitHub

Geliştirme Cursor IDE, çalışma zamanı Docker Compose, kaynak kontrolü GitHub (`sezgin273-ai`) ile yönetilir.

## ADR-008 — Observability: Superset (varsayılan) | Metabase

BI katmanı Apache Superset (varsayılan, Apache-2.0) veya Metabase; `BI_TOOL` env ile seçilir.
