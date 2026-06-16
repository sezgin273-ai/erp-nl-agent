DROP VIEW IF EXISTS rpt.vw_fact_fatura CASCADE;
CREATE VIEW rpt.vw_fact_fatura AS
SELECT
  i.LOGICALREF                           AS fatura_id,
  i.CLIENTREF                            AS cari_id,
  i.FICHENO                              AS fatura_no,
  i.DATE_                                AS tarih,
  CASE i.TRCODE
    WHEN 7 THEN 'satis'
    WHEN 8 THEN 'satis_iade'
    WHEN 1 THEN 'alis'
    WHEN 2 THEN 'alis_iade'
    ELSE 'diger'
  END                                    AS fatura_tipi,
  i.GROSSTOTAL                           AS brut_tutar,
  i.TOTALDISCOUNTS                       AS iskonto_tutar,
  i.NETTOTAL                             AS net_tutar,
  i.TOTALVAT                             AS kdv_tutar,
  (i.NETTOTAL + i.TOTALVAT)              AS genel_toplam,
  CASE WHEN i.GROSSTOTAL = 0 THEN 0
       ELSE round(i.TOTALDISCOUNTS / i.GROSSTOTAL, 4)
  END                                    AS iskonto_oran,
  (i.CANCELLED = 1)                      AS iptal_mi
FROM LG_001_01_INVOICE i;
