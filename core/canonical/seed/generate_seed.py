#!/usr/bin/env python3
"""Deterministic synthetic LG_ seed generator (WP1.1)."""

from __future__ import annotations

import random
from collections import defaultdict
from datetime import date, timedelta
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

from faker import Faker

# ── Determinism contract ──────────────────────────────────────────────────────
random.seed(42)
fake = Faker("tr_TR")
Faker.seed(42)

ASOF_DATE = date(2026, 6, 1)
DATE_START = date(2025, 6, 1)
DATE_END = date(2026, 5, 31)
DATE_SPAN_DAYS = (DATE_END - DATE_START).days

OUT_DIR = Path(__file__).resolve().parent / "out"
GOLDEN_PATH = Path(__file__).resolve().parent / "golden_numbers.md"

# ── TRCODE mappings (canonical Bölüm 7, birebir) ─────────────────────────────
TRCODE_SIGN: dict[int, int] = {
    1: 1,
    2: 0,
    3: 0,
    4: 1,
    7: 0,
    8: 1,
    31: 1,
    32: 1,
}

TRCODE_WEIGHTS: list[tuple[int, int]] = [
    (3, 25),
    (1, 25),
    (2, 15),
    (4, 10),
    (31, 8),
    (32, 5),
    (7, 6),
    (8, 6),
]

INVOICE_TRCODE_TIP: dict[int, str] = {
    7: "satis",
    8: "satis_iade",
    1: "alis",
    2: "alis_iade",
}

INVOICE_TRCODE_WEIGHTS: list[tuple[int, int]] = [
    (7, 60),
    (8, 10),
    (1, 20),
    (2, 10),
]

CSCARD_CURRSTAT_LABEL: dict[int, str] = {
    1: "portföyde",
    2: "tahsilde",
    3: "tahsil_edildi",
    4: "karşılıksız",
    5: "ciro",
}

CSCARD_CURRSTAT_WEIGHTS: list[tuple[int, int]] = [
    (1, 30),
    (2, 20),
    (3, 30),
    (4, 10),
    (5, 10),
]

CARDTYPE_WEIGHTS: list[tuple[int, int]] = [(1, 40), (2, 40), (3, 20)]
CSTYPE_WEIGHTS: list[tuple[int, int]] = [(1, 60), (2, 40)]
DOC_OUR_WEIGHTS: list[tuple[int, int]] = [(0, 70), (1, 30)]
SIGN_KB_WEIGHTS: list[tuple[int, int]] = [(0, 55), (1, 45)]


def _weighted_choice(pool: list[tuple[int, int]]) -> int:
    codes, weights = zip(*pool)
    return random.choices(codes, weights=weights, k=1)[0]


def _rand_date() -> date:
    return DATE_START + timedelta(days=random.randint(0, DATE_SPAN_DAYS))


def _rand_amount() -> Decimal:
    cents = random.randint(50000, 25000000)
    return Decimal(cents) / Decimal(100)


def _fmt_num(value: Decimal | float | int) -> str:
    d = Decimal(str(value)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    return f"{d:.2f}"


def _sql_str(value: str | None) -> str:
    if value is None:
        return "NULL"
    return "'" + value.replace("'", "''") + "'"


def _sql_val(value: object) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, Decimal):
        return _fmt_num(value)
    if isinstance(value, int):
        return str(value)
    if isinstance(value, str):
        return _sql_str(value)
    return str(value)


def _write_inserts(path: Path, table: str, columns: list[str], rows: list[tuple]) -> None:
    if not rows:
        path.write_text(f"-- {table}: no rows\n", encoding="utf-8")
        return
    col_list = ", ".join(columns)
    lines: list[str] = []
    batch: list[str] = []
    for row in rows:
        vals = ", ".join(_sql_val(v) for v in row)
        batch.append(f"  ({vals})")
        if len(batch) >= 100:
            lines.append(f"INSERT INTO {table} ({col_list}) VALUES\n" + ",\n".join(batch) + ";\n")
            batch = []
    if batch:
        lines.append(f"INSERT INTO {table} ({col_list}) VALUES\n" + ",\n".join(batch) + ";\n")
    path.write_text("".join(lines), encoding="utf-8")


def generate_clcard() -> list[dict]:
    rows: list[dict] = []
    cities = ["İstanbul", "Ankara", "İzmir", "Bursa", "Antalya", "Adana", "Konya", "Gaziantep"]
    segments = ["A", "B", "C", "D"]
    for i in range(50):
        logicalref = 1001 + i
        code = f"120.01.{i + 1:03d}"
        rows.append(
            {
                "LOGICALREF": logicalref,
                "CODE": code,
                "DEFINITION_": fake.company(),
                "CARDTYPE": _weighted_choice(CARDTYPE_WEIGHTS),
                "TAXNR": f"9990000{i + 1:03d}",
                "TCKNO": None,
                "TAXOFFICE": fake.city() + " VD",
                "CITY": cities[i % len(cities)],
                "COUNTRY": "Türkiye",
                "CREDITLIMIT": _rand_amount(),
                "RISKLIMIT": _rand_amount(),
                "CLORDER": segments[i % len(segments)],
                "ACTIVE": 0,
            }
        )
    return rows


def generate_clfline(clcard: list[dict]) -> list[dict]:
    clientrefs = [c["LOGICALREF"] for c in clcard]
    codes = [tc for tc, _ in TRCODE_WEIGHTS]
    weights = [w for _, w in TRCODE_WEIGHTS]
    trcodes = list(codes) + random.choices(codes, weights=weights, k=1492)

    cancelled_indices = set(random.sample(range(1500), 45))

    rows: list[dict] = []
    for i in range(1500):
        trcode = trcodes[i]
        txn_date = _rand_date()
        due_offset = random.randint(0, 120)
        rows.append(
            {
                "LOGICALREF": 10001 + i,
                "CLIENTREF": random.choice(clientrefs),
                "DATE_": txn_date,
                "TRCODE": trcode,
                "AMOUNT": _rand_amount(),
                "SIGN": TRCODE_SIGN[trcode],
                "DUEDATE": txn_date + timedelta(days=due_offset),
                "FICHENO": f"CF{i + 1:05d}",
                "DOCODE": f"DOC{i + 1:05d}",
                "LINEEXP": fake.sentence(nb_words=4),
                "CANCELLED": 1 if i in cancelled_indices else 0,
            }
        )
    return rows


def generate_invoice(clcard: list[dict]) -> list[dict]:
    clientrefs = [c["LOGICALREF"] for c in clcard]
    trcode_pool = [tc for tc, w in INVOICE_TRCODE_WEIGHTS for _ in range(w)]
    high_discount_indices = set(random.sample(range(300), 15))
    cancelled_indices = set(random.sample(range(300), 9))

    rows: list[dict] = []
    for i in range(300):
        trcode = random.choice(trcode_pool)
        gross = _rand_amount()
        if i in high_discount_indices:
            disc_rate = Decimal(random.randint(40, 60)) / Decimal(100)
        else:
            disc_rate = Decimal(random.randint(0, 15)) / Decimal(100)
        discounts = (gross * disc_rate).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
        net = gross - discounts
        vat = (net * Decimal("0.20")).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
        rows.append(
            {
                "LOGICALREF": 20001 + i,
                "CLIENTREF": random.choice(clientrefs),
                "FICHENO": f"FT{i + 1:05d}",
                "DATE_": _rand_date(),
                "TRCODE": trcode,
                "GROSSTOTAL": gross,
                "TOTALDISCOUNTS": discounts,
                "NETTOTAL": net,
                "TOTALVAT": vat,
                "CANCELLED": 1 if i in cancelled_indices else 0,
            }
        )
    return rows


def generate_cscard(clcard: list[dict]) -> list[dict]:
    clientrefs = [c["LOGICALREF"] for c in clcard]
    cancelled_indices = set(random.sample(range(100), 3))
    banks = ["BNK001", "BNK002", "BNK003", "BNK004", "BNK005"]

    rows: list[dict] = []
    for i in range(100):
        rows.append(
            {
                "LOGICALREF": 30001 + i,
                "CLIENTREF": random.choice(clientrefs),
                "CSTYPE": _weighted_choice(CSTYPE_WEIGHTS),
                "DOC_OUR": _weighted_choice(DOC_OUR_WEIGHTS),
                "AMOUNT": _rand_amount(),
                "DUEDATE": _rand_date(),
                "CURRSTAT": _weighted_choice(CSCARD_CURRSTAT_WEIGHTS),
                "BANKACCREF": random.choice(banks),
                "CANCELLED": 1 if i in cancelled_indices else 0,
            }
        )
    return rows


def generate_kslines(clcard: list[dict]) -> list[dict]:
    clientrefs = [c["LOGICALREF"] for c in clcard]
    null_indices = set(random.sample(range(200), 40))
    kasa_codes = ["KS001", "KS002", "KS003"]

    rows: list[dict] = []
    for i in range(200):
        rows.append(
            {
                "LOGICALREF": 40001 + i,
                "CLIENTREF": None if i in null_indices else random.choice(clientrefs),
                "KSREF": random.choice(kasa_codes),
                "DATE_": _rand_date(),
                "SIGN": _weighted_choice(SIGN_KB_WEIGHTS),
                "AMOUNT": _rand_amount(),
                "LINEEXP": fake.sentence(nb_words=3),
            }
        )
    return rows


def generate_bnfline(clcard: list[dict]) -> list[dict]:
    clientrefs = [c["LOGICALREF"] for c in clcard]
    null_indices = set(random.sample(range(200), 40))
    bank_codes = ["BNK001", "BNK002", "BNK003", "BNK004"]

    rows: list[dict] = []
    for i in range(200):
        rows.append(
            {
                "LOGICALREF": 50001 + i,
                "CLIENTREF": None if i in null_indices else random.choice(clientrefs),
                "BANKACCREF": random.choice(bank_codes),
                "DATE_": _rand_date(),
                "SIGN": _weighted_choice(SIGN_KB_WEIGHTS),
                "AMOUNT": _rand_amount(),
                "LINEEXP": fake.sentence(nb_words=3),
            }
        )
    return rows


def compute_golden(
    clcard: list[dict],
    clfline: list[dict],
    invoice: list[dict],
    cscard: list[dict],
    kslines: list[dict],
    bnfline: list[dict],
) -> str:
    code_map = {c["LOGICALREF"]: c for c in clcard}
    active_clf = [r for r in clfline if r["CANCELLED"] == 0]

    sum_borc = sum(r["AMOUNT"] for r in active_clf if r["SIGN"] == 0)
    sum_alacak = sum(r["AMOUNT"] for r in active_clf if r["SIGN"] == 1)
    net_bakiye = sum_borc - sum_alacak
    vadesi_gecmis = sum(
        r["AMOUNT"] for r in active_clf if r["SIGN"] == 0 and r["DUEDATE"] < ASOF_DATE
    )

    balances: dict[int, Decimal] = defaultdict(lambda: Decimal(0))
    for r in active_clf:
        if r["SIGN"] == 0:
            balances[r["CLIENTREF"]] += r["AMOUNT"]
        else:
            balances[r["CLIENTREF"]] -= r["AMOUNT"]
    top5 = sorted(balances.items(), key=lambda x: (-x[1], code_map[x[0]]["CODE"]))[:5]

    active_inv = [r for r in invoice if r["CANCELLED"] == 0]
    inv_net = sum(r["NETTOTAL"] for r in active_inv)
    inv_vat = sum(r["TOTALVAT"] for r in active_inv)
    inv_genel = inv_net + inv_vat
    tip_breakdown: dict[str, dict] = defaultdict(lambda: {"adet": 0, "net": Decimal(0)})
    for r in active_inv:
        tip = INVOICE_TRCODE_TIP[r["TRCODE"]]
        tip_breakdown[tip]["adet"] += 1
        tip_breakdown[tip]["net"] += r["NETTOTAL"]

    active_cs = [r for r in cscard if r["CANCELLED"] == 0]
    cs_sum = sum(r["AMOUNT"] for r in active_cs)
    cs_stat: dict[str, dict] = defaultdict(lambda: {"adet": 0, "tutar": Decimal(0)})
    for r in active_cs:
        label = CSCARD_CURRSTAT_LABEL[r["CURRSTAT"]]
        cs_stat[label]["adet"] += 1
        cs_stat[label]["tutar"] += r["AMOUNT"]

    def kb_totals(rows: list[dict]) -> tuple[Decimal, Decimal]:
        giris = sum(r["AMOUNT"] for r in rows if r["SIGN"] == 0)
        cikis = sum(r["AMOUNT"] for r in rows if r["SIGN"] == 1)
        return giris, cikis

    ks_giris, ks_cikis = kb_totals(kslines)
    bn_giris, bn_cikis = kb_totals(bnfline)

    lines = [
        "# Golden Numbers — WP1.1 Sentetik Seed (deterministik, seed=42, ASOF=2026-06-01)",
        "",
        "## fact_cari_hareket (CLFLINE, iptal hariç)",
        f"- satir_sayisi: {len(active_clf)}",
        f"- SUM(borc):   {_fmt_num(sum_borc)}",
        f"- SUM(alacak): {_fmt_num(sum_alacak)}",
        f"- net_bakiye (SUM(borc)-SUM(alacak)): {_fmt_num(net_bakiye)}",
        f"- vadesi_gecmis_tutar (SUM(borc) WHERE DUEDATE < 2026-06-01): {_fmt_num(vadesi_gecmis)}",
        "",
        "## Top 5 cari bakiye (SUM(borc)-SUM(alacak) per cari, desc)",
        "| sira | cari_kodu | cari_unvan | bakiye |",
        "|------|-----------|------------|--------|",
    ]
    for idx, (cref, bal) in enumerate(top5, 1):
        c = code_map[cref]
        lines.append(f"| {idx} | {c['CODE']} | {c['DEFINITION_']} | {_fmt_num(bal)} |")

    lines += [
        "",
        "## fact_fatura (INVOICE, iptal hariç)",
        f"- satir_sayisi: {len(active_inv)}",
        f"- SUM(net_tutar): {_fmt_num(inv_net)}",
        f"- SUM(kdv_tutar): {_fmt_num(inv_vat)}",
        f"- SUM(genel_toplam): {_fmt_num(inv_genel)}",
        "- fatura_tipi kırılımı:",
    ]
    for tip in ("satis", "satis_iade", "alis", "alis_iade"):
        b = tip_breakdown[tip]
        lines.append(f"  - {tip}: adet={b['adet']}, net={_fmt_num(b['net'])}")

    lines += [
        "",
        "## fact_cek_senet (CSCARD, iptal hariç)",
        f"- adet: {len(active_cs)}",
        f"- SUM(tutar): {_fmt_num(cs_sum)}",
        "- portfoy_durumu kırılımı:",
    ]
    for stat in ("portföyde", "tahsilde", "tahsil_edildi", "karşılıksız", "ciro"):
        s = cs_stat[stat]
        lines.append(f"  - {stat}: adet={s['adet']}, tutar={_fmt_num(s['tutar'])}")

    lines += [
        "",
        "## fact_kasa_banka_hareket (KSLINES+BNFLINE)",
        f"- SUM(giris) [SIGN=0]: {_fmt_num(ks_giris + bn_giris)}",
        f"- SUM(cikis) [SIGN=1]: {_fmt_num(ks_cikis + bn_cikis)}",
        "- kaynak kırılımı:",
        f"  - kasa: giris={_fmt_num(ks_giris)}, cikis={_fmt_num(ks_cikis)}",
        f"  - banka: giris={_fmt_num(bn_giris)}, cikis={_fmt_num(bn_cikis)}",
        "",
    ]
    return "\n".join(lines)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    print("WP1.1 seed generator (seed=42, ASOF=2026-06-01)")
    clcard = generate_clcard()
    clfline = generate_clfline(clcard)
    invoice = generate_invoice(clcard)
    cscard = generate_cscard(clcard)
    kslines = generate_kslines(clcard)
    bnfline = generate_bnfline(clcard)

    print(f"  CLCARD:   {len(clcard)} rows")
    print(f"  CLFLINE:  {len(clfline)} rows")
    print(f"  INVOICE:  {len(invoice)} rows")
    print(f"  CSCARD:   {len(cscard)} rows")
    print(f"  KSLINES:  {len(kslines)} rows")
    print(f"  BNFLINE:  {len(bnfline)} rows")

    _write_inserts(
        OUT_DIR / "10_seed_clcard.sql",
        "LG_001_CLCARD",
        [
            "LOGICALREF", "CODE", "DEFINITION_", "CARDTYPE", "TAXNR", "TCKNO",
            "TAXOFFICE", "CITY", "COUNTRY", "CREDITLIMIT", "RISKLIMIT", "CLORDER", "ACTIVE",
        ],
        [
            (
                r["LOGICALREF"], r["CODE"], r["DEFINITION_"], r["CARDTYPE"], r["TAXNR"],
                r["TCKNO"], r["TAXOFFICE"], r["CITY"], r["COUNTRY"], r["CREDITLIMIT"],
                r["RISKLIMIT"], r["CLORDER"], r["ACTIVE"],
            )
            for r in sorted(clcard, key=lambda x: x["LOGICALREF"])
        ],
    )
    _write_inserts(
        OUT_DIR / "20_seed_clfline.sql",
        "LG_001_01_CLFLINE",
        [
            "LOGICALREF", "CLIENTREF", "DATE_", "TRCODE", "AMOUNT", "SIGN",
            "DUEDATE", "FICHENO", "DOCODE", "LINEEXP", "CANCELLED",
        ],
        [
            (
                r["LOGICALREF"], r["CLIENTREF"], r["DATE_"].isoformat(), r["TRCODE"],
                r["AMOUNT"], r["SIGN"], r["DUEDATE"].isoformat(), r["FICHENO"],
                r["DOCODE"], r["LINEEXP"], r["CANCELLED"],
            )
            for r in sorted(clfline, key=lambda x: x["LOGICALREF"])
        ],
    )
    _write_inserts(
        OUT_DIR / "30_seed_invoice.sql",
        "LG_001_01_INVOICE",
        [
            "LOGICALREF", "CLIENTREF", "FICHENO", "DATE_", "TRCODE",
            "GROSSTOTAL", "TOTALDISCOUNTS", "NETTOTAL", "TOTALVAT", "CANCELLED",
        ],
        [
            (
                r["LOGICALREF"], r["CLIENTREF"], r["FICHENO"], r["DATE_"].isoformat(),
                r["TRCODE"], r["GROSSTOTAL"], r["TOTALDISCOUNTS"], r["NETTOTAL"],
                r["TOTALVAT"], r["CANCELLED"],
            )
            for r in sorted(invoice, key=lambda x: x["LOGICALREF"])
        ],
    )
    _write_inserts(
        OUT_DIR / "40_seed_cscard.sql",
        "LG_001_01_CSCARD",
        [
            "LOGICALREF", "CLIENTREF", "CSTYPE", "DOC_OUR", "AMOUNT",
            "DUEDATE", "CURRSTAT", "BANKACCREF", "CANCELLED",
        ],
        [
            (
                r["LOGICALREF"], r["CLIENTREF"], r["CSTYPE"], r["DOC_OUR"],
                r["AMOUNT"], r["DUEDATE"].isoformat(), r["CURRSTAT"],
                r["BANKACCREF"], r["CANCELLED"],
            )
            for r in sorted(cscard, key=lambda x: x["LOGICALREF"])
        ],
    )
    _write_inserts(
        OUT_DIR / "50_seed_kslines.sql",
        "LG_001_01_KSLINES",
        ["LOGICALREF", "CLIENTREF", "KSREF", "DATE_", "SIGN", "AMOUNT", "LINEEXP"],
        [
            (
                r["LOGICALREF"], r["CLIENTREF"], r["KSREF"], r["DATE_"].isoformat(),
                r["SIGN"], r["AMOUNT"], r["LINEEXP"],
            )
            for r in sorted(kslines, key=lambda x: x["LOGICALREF"])
        ],
    )
    _write_inserts(
        OUT_DIR / "60_seed_bnfline.sql",
        "LG_001_01_BNFLINE",
        ["LOGICALREF", "CLIENTREF", "BANKACCREF", "DATE_", "SIGN", "AMOUNT", "LINEEXP"],
        [
            (
                r["LOGICALREF"], r["CLIENTREF"], r["BANKACCREF"], r["DATE_"].isoformat(),
                r["SIGN"], r["AMOUNT"], r["LINEEXP"],
            )
            for r in sorted(bnfline, key=lambda x: x["LOGICALREF"])
        ],
    )

    golden = compute_golden(clcard, clfline, invoice, cscard, kslines, bnfline)
    GOLDEN_PATH.write_text(golden, encoding="utf-8")
    print(f"  golden_numbers.md written")
    print("done.")


if __name__ == "__main__":
    main()
