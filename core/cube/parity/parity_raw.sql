-- 1) cari_bakiye  → golden: borc 79.672.126,01 / alacak 101.167.256,12 / net -21.495.130,11
SELECT SUM(borc) AS sum_borc, SUM(alacak) AS sum_alacak,
       SUM(borc) - SUM(alacak) AS cari_bakiye
FROM rpt.vw_fact_cari_hareket WHERE NOT iptal_mi;

-- 2) vadesi_gecmis_tutar (ASOF sabiti, now() YOK) → golden: 64.570.911,20
SELECT SUM(borc) AS vadesi_gecmis_tutar
FROM rpt.vw_fact_cari_hareket
WHERE NOT iptal_mi AND vade_tarihi < DATE '2026-06-01';

-- 3) yaşlandırma kovaları (sum = vadesi_gecmis_tutar invariantı) — yeni golden, aynı mantık
SELECT
  SUM(borc) FILTER (WHERE DATE '2026-06-01' - vade_tarihi <= 30)            AS k0_30,
  SUM(borc) FILTER (WHERE DATE '2026-06-01' - vade_tarihi BETWEEN 31 AND 60) AS k31_60,
  SUM(borc) FILTER (WHERE DATE '2026-06-01' - vade_tarihi BETWEEN 61 AND 90) AS k61_90,
  SUM(borc) FILTER (WHERE DATE '2026-06-01' - vade_tarihi > 90)             AS k90p
FROM rpt.vw_fact_cari_hareket
WHERE NOT iptal_mi AND vade_tarihi < DATE '2026-06-01';

-- 4) ortalama_iskonto_oran (ağırlıklı) — yeni golden, aynı mantık
SELECT SUM(iskonto_tutar) AS sum_iskonto, SUM(brut_tutar) AS sum_brut,
       SUM(iskonto_tutar) / NULLIF(SUM(brut_tutar), 0) AS ortalama_iskonto_oran
FROM rpt.vw_fact_fatura WHERE NOT iptal_mi;

-- 5) Top-5 cari bakiye (Cube cari_bakiye × dim_cari kırılımı ile birebir)
SELECT d.cari_kodu, d.cari_unvan, SUM(f.borc) - SUM(f.alacak) AS cari_bakiye
FROM rpt.vw_fact_cari_hareket f
JOIN rpt.vw_dim_cari d ON d.cari_id = f.cari_id
WHERE NOT f.iptal_mi
GROUP BY d.cari_kodu, d.cari_unvan
ORDER BY cari_bakiye DESC LIMIT 5;

-- 6) Fatura toplamları (sanity, mevcut golden) → net 32.900.277,40 / KDV 6.580.055,38 / genel 39.480.332,78
SELECT SUM(net_tutar) AS sum_net, SUM(kdv_tutar) AS sum_kdv, SUM(genel_toplam) AS sum_genel
FROM rpt.vw_fact_fatura WHERE NOT iptal_mi;
