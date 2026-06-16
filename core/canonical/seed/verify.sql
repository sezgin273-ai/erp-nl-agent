-- verify.sql — LG_ tabloları üzerinde parity gate sorguları (ASOF=2026-06-01 sabit)
-- Çıktı golden_numbers.md ile karşılaştırılır.

\echo '=== fact_cari_hareket toplamları (iptal hariç) ==='
SELECT
  COUNT(*) AS satir_sayisi,
  SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END) AS sum_borc,
  SUM(CASE WHEN SIGN = 1 THEN AMOUNT ELSE 0 END) AS sum_alacak,
  SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END)
    - SUM(CASE WHEN SIGN = 1 THEN AMOUNT ELSE 0 END) AS net_bakiye
FROM LG_001_01_CLFLINE
WHERE CANCELLED = 0;

\echo '=== vadesi geçmiş borç (DUEDATE < ASOF) ==='
SELECT SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END) AS vadesi_gecmis_tutar
FROM LG_001_01_CLFLINE
WHERE CANCELLED = 0 AND DUEDATE < DATE '2026-06-01';

\echo '=== top 5 cari bakiye ==='
SELECT c.CODE AS cari_kodu,
       c.DEFINITION_ AS cari_unvan,
       SUM(CASE WHEN f.SIGN = 0 THEN f.AMOUNT ELSE 0 END)
         - SUM(CASE WHEN f.SIGN = 1 THEN f.AMOUNT ELSE 0 END) AS bakiye
FROM LG_001_01_CLFLINE f
JOIN LG_001_CLCARD c ON c.LOGICALREF = f.CLIENTREF
WHERE f.CANCELLED = 0
GROUP BY c.CODE, c.DEFINITION_
ORDER BY bakiye DESC, c.CODE ASC
LIMIT 5;

\echo '=== fact_fatura toplamları (iptal hariç) ==='
SELECT
  COUNT(*) AS satir_sayisi,
  SUM(NETTOTAL) AS sum_net_tutar,
  SUM(TOTALVAT) AS sum_kdv_tutar,
  SUM(NETTOTAL + TOTALVAT) AS sum_genel_toplam
FROM LG_001_01_INVOICE
WHERE CANCELLED = 0;

\echo '=== fatura_tipi kırılımı ==='
SELECT
  CASE TRCODE
    WHEN 7 THEN 'satis'
    WHEN 8 THEN 'satis_iade'
    WHEN 1 THEN 'alis'
    WHEN 2 THEN 'alis_iade'
  END AS fatura_tipi,
  COUNT(*) AS adet,
  SUM(NETTOTAL) AS net
FROM LG_001_01_INVOICE
WHERE CANCELLED = 0
GROUP BY TRCODE
ORDER BY fatura_tipi;

\echo '=== fact_cek_senet (iptal hariç) ==='
SELECT COUNT(*) AS adet, SUM(AMOUNT) AS sum_tutar
FROM LG_001_01_CSCARD
WHERE CANCELLED = 0;

\echo '=== portfoy_durumu kırılımı ==='
SELECT
  CASE CURRSTAT
    WHEN 1 THEN 'portföyde'
    WHEN 2 THEN 'tahsilde'
    WHEN 3 THEN 'tahsil_edildi'
    WHEN 4 THEN 'karşılıksız'
    WHEN 5 THEN 'ciro'
  END AS portfoy_durumu,
  COUNT(*) AS adet,
  SUM(AMOUNT) AS tutar
FROM LG_001_01_CSCARD
WHERE CANCELLED = 0
GROUP BY CURRSTAT
ORDER BY portfoy_durumu;

\echo '=== kasa/banka toplamları ==='
SELECT
  SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END) AS sum_giris,
  SUM(CASE WHEN SIGN = 1 THEN AMOUNT ELSE 0 END) AS sum_cikis
FROM (
  SELECT SIGN, AMOUNT FROM LG_001_01_KSLINES
  UNION ALL
  SELECT SIGN, AMOUNT FROM LG_001_01_BNFLINE
) kb;

\echo '=== kaynak kırılımı ==='
SELECT 'kasa' AS kaynak,
  SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END) AS giris,
  SUM(CASE WHEN SIGN = 1 THEN AMOUNT ELSE 0 END) AS cikis
FROM LG_001_01_KSLINES
UNION ALL
SELECT 'banka',
  SUM(CASE WHEN SIGN = 0 THEN AMOUNT ELSE 0 END),
  SUM(CASE WHEN SIGN = 1 THEN AMOUNT ELSE 0 END)
FROM LG_001_01_BNFLINE;
