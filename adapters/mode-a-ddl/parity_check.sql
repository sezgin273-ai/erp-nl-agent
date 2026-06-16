-- parity_check.sql — rpt canonical view'ları üzerinde golden_numbers.md karşılaştırması
-- ASOF sabiti: DATE '2026-06-01' (now()/CURRENT_DATE YOK)

-- 1) Cari hareket (iptal hariç) — golden: 1455 / 79.672.126,01 / 101.167.256,12 / -21.495.130,11
SELECT COUNT(*) AS satir,
       SUM(borc) AS sum_borc,
       SUM(alacak) AS sum_alacak,
       SUM(borc) - SUM(alacak) AS net_bakiye
FROM rpt.vw_fact_cari_hareket
WHERE NOT iptal_mi;

-- 2) Vadesi geçmiş (ASOF sabiti) — golden: 64.570.911,20
SELECT SUM(borc) AS vadesi_gecmis
FROM rpt.vw_fact_cari_hareket
WHERE NOT iptal_mi AND vade_tarihi < DATE '2026-06-01';

-- 3) iptal_mi == CANCELLED=0 eşitliği (ikisi de 1455 olmalı)
SELECT
  (SELECT COUNT(*) FROM rpt.vw_fact_cari_hareket WHERE NOT iptal_mi) AS view_aktif,
  (SELECT COUNT(*) FROM LG_001_01_CLFLINE WHERE CANCELLED = 0)       AS ham_aktif;

-- 4) Top-5 cari bakiye (golden ile sıra+kod+tutar birebir)
SELECT d.cari_kodu, d.cari_unvan,
       SUM(f.borc) - SUM(f.alacak) AS bakiye
FROM rpt.vw_fact_cari_hareket f
JOIN rpt.vw_dim_cari d ON d.cari_id = f.cari_id
WHERE NOT f.iptal_mi
GROUP BY d.cari_kodu, d.cari_unvan
ORDER BY bakiye DESC
LIMIT 5;

-- 5) Fatura (iptal hariç) — golden net=32.900.277,40 / KDV=6.580.055,38 / genel=39.480.332,78
SELECT COUNT(*) AS adet,
       SUM(net_tutar) AS sum_net,
       SUM(kdv_tutar) AS sum_kdv,
       SUM(genel_toplam) AS sum_genel
FROM rpt.vw_fact_fatura
WHERE NOT iptal_mi;

SELECT fatura_tipi, COUNT(*) AS adet, SUM(net_tutar) AS sum_net
FROM rpt.vw_fact_fatura WHERE NOT iptal_mi
GROUP BY fatura_tipi ORDER BY fatura_tipi;

-- 6) Çek-senet (iptal hariç) + portföy kırılımı
SELECT COUNT(*) AS adet, SUM(tutar) AS sum_tutar
FROM rpt.vw_fact_cek_senet WHERE NOT iptal_mi;

SELECT portfoy_durumu, COUNT(*) AS adet, SUM(tutar) AS sum_tutar
FROM rpt.vw_fact_cek_senet WHERE NOT iptal_mi
GROUP BY portfoy_durumu ORDER BY portfoy_durumu;

-- 7) Kasa+banka — golden giriş=24.997.736,69 / çıkış=24.815.314,22
SELECT
  SUM(CASE WHEN yon = 'giriş' THEN tutar ELSE 0 END) AS sum_giris,
  SUM(CASE WHEN yon = 'çıkış' THEN tutar ELSE 0 END) AS sum_cikis
FROM rpt.vw_fact_kasa_banka_hareket;

SELECT kaynak,
  SUM(CASE WHEN yon = 'giriş' THEN tutar ELSE 0 END) AS sum_giris,
  SUM(CASE WHEN yon = 'çıkış' THEN tutar ELSE 0 END) AS sum_cikis
FROM rpt.vw_fact_kasa_banka_hareket
GROUP BY kaynak ORDER BY kaynak;
