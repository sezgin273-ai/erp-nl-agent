# Golden Numbers — WP1.1 Sentetik Seed (deterministik, seed=42, ASOF=2026-06-01)

## fact_cari_hareket (CLFLINE, iptal hariç)
- satir_sayisi: 1455
- SUM(borc):   79672126.01
- SUM(alacak): 101167256.12
- net_bakiye (SUM(borc)-SUM(alacak)): -21495130.11
- vadesi_gecmis_tutar (SUM(borc) WHERE DUEDATE < 2026-06-01): 64570911.20

## Top 5 cari bakiye (SUM(borc)-SUM(alacak) per cari, desc)
| sira | cari_kodu | cari_unvan | bakiye |
|------|-----------|------------|--------|
| 1 | 120.01.003 | Çorlu Ltd. | 1731125.01 |
| 2 | 120.01.025 | Limak Yatırım | 1479264.23 |
| 3 | 120.01.015 | Aslan İhsanoğlu Şti. | 1170195.82 |
| 4 | 120.01.022 | Şener Ltd. | 855639.69 |
| 5 | 120.01.046 | Bilir Bilge San. | 507986.24 |

## fact_fatura (INVOICE, iptal hariç)
- satir_sayisi: 291
- SUM(net_tutar): 32900277.40
- SUM(kdv_tutar): 6580055.38
- SUM(genel_toplam): 39480332.78
- fatura_tipi kırılımı:
  - satis: adet=174, net=19584465.78
  - satis_iade: adet=23, net=2863932.41
  - alis: adet=62, net=7061579.01
  - alis_iade: adet=32, net=3390300.20

## fact_cek_senet (CSCARD, iptal hariç)
- adet: 97
- SUM(tutar): 11801709.84
- portfoy_durumu kırılımı:
  - portföyde: adet=25, tutar=3313796.34
  - tahsilde: adet=23, tutar=2947325.52
  - tahsil_edildi: adet=27, tutar=3168757.59
  - karşılıksız: adet=13, tutar=1617902.67
  - ciro: adet=9, tutar=753927.72

## fact_kasa_banka_hareket (KSLINES+BNFLINE)
- SUM(giris) [SIGN=0]: 24997736.69
- SUM(cikis) [SIGN=1]: 24815314.22
- kaynak kırılımı:
  - kasa: giris=13845430.07, cikis=11453395.19
  - banka: giris=11152306.62, cikis=13361919.03
