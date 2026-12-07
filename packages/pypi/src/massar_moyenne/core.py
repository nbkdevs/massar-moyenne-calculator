"""Unofficial Moroccan grade (moyenne) calculator. Offline; see packages/SPEC.md."""
from __future__ import annotations

import datetime as _dt
import math
import re
from typing import Iterable, List, Optional, Sequence, Tuple, Union

Number = Union[int, float, str]
MAX = 2000


def _hundredths(x: Number, what: str) -> int:
    if isinstance(x, str):
        x = float(x.strip().replace(",", "."))
    if isinstance(x, bool) or not isinstance(x, (int, float)) or not math.isfinite(x):
        raise ValueError(f"{what} must be a finite number")
    return math.floor(x * 100 + 0.5 + 1e-9)


def _grade(x: Number) -> int:
    g = _hundredths(x, "grade")
    if g < 0 or g > MAX:
        raise ValueError("grade must be between 0 and 20")
    return g


def _coef(x: Number) -> int:
    c = _hundredths(x, "coefficient")
    if c <= 0:
        raise ValueError("coefficient must be greater than 0")
    return c


def _div_half_up(n: int, d: int) -> int:
    return (2 * n + d) // (2 * d)


def _div_ceil(n: int, d: int) -> int:
    return -((-n) // d)


def subject_average(marks: Sequence[Number]) -> float:
    if not marks:
        raise ValueError("at least one mark is required")
    return _div_half_up(sum(_grade(m) for m in marks), len(marks)) / 100


def weighted_average(items: Iterable[Tuple[Number, Number]]) -> float:
    num = den = 0
    for g, c in items:
        gg, cc = _grade(g), _coef(c)
        num += gg * cc
        den += cc
    if den == 0:
        raise ValueError("at least one subject is required")
    return _div_half_up(num, den) / 100


def year_average(s1: Number, s2: Number) -> float:
    return _div_half_up(_grade(s1) + _grade(s2), 2) / 100


def bac_average(national: Number, regional: Number, continuous: Number) -> float:
    return _div_half_up(2 * _grade(national) + _grade(regional) + _grade(continuous), 4) / 100


def required_national(target: Optional[Number], regional: Number, continuous: Number) -> dict:
    if target is None:
        target = 10
    n = _div_ceil(4 * _grade(target) - _grade(regional) - _grade(continuous), 2)
    if n <= 0:
        return {"value": 0, "status": "secured"}
    if n > MAX:
        return {"value": n / 100, "status": "impossible"}
    return {"value": n / 100, "status": "reachable"}


MENTIONS = [
    {"key": "ajourne", "min": 0, "fr": "Non admis", "ar": "غير ناجح", "en": "Not passed"},
    {"key": "passable", "min": 10, "fr": "Passable", "ar": "مقبول", "en": "Pass"},
    {"key": "assez_bien", "min": 12, "fr": "Assez bien", "ar": "مستحسن", "en": "Fairly good"},
    {"key": "bien", "min": 14, "fr": "Bien", "ar": "حسن", "en": "Good"},
    {"key": "tres_bien", "min": 16, "fr": "Très bien", "ar": "حسن جدا", "en": "Very good"},
]


def mention(average: Number) -> dict:
    g = _grade(average)
    m = MENTIONS[0]
    for x in MENTIONS:
        if g >= x["min"] * 100:
            m = x
    return {k: m[k] for k in ("key", "fr", "ar", "en")}


_DOMAIN = re.compile(r"@taalim\.ma$", re.I)


def normalize_massar_code(text: str) -> str:
    return _DOMAIN.sub("", re.sub(r"\s+", "", text or "")).upper()


def check_massar_code(text: str) -> dict:
    raw = text or ""
    normalized = normalize_massar_code(raw)
    if not normalized:
        return {"normalized": "", "valid": False, "problems": ["empty"]}
    problems: List[str] = []
    if re.search(r"\s", raw):
        problems.append("has_spaces")
    if re.search(r"@taalim\.ma\s*$", raw.strip(), re.I):
        problems.append("has_domain")
    bare = _DOMAIN.sub("", re.sub(r"\s+", "", raw))
    if bare != bare.upper():
        problems.append("lowercase")
    if not re.match(r"[A-Z]", normalized):
        problems.append("first_not_letter")
    if len(normalized) != 10:
        problems.append("wrong_length")
    if re.search(r"[^0-9]", normalized[1:]):
        problems.append("non_digit")
    valid = re.fullmatch(r"[A-Z][0-9]{9}", normalized) is not None
    return {"normalized": normalized, "valid": valid, "problems": problems}


CALENDAR = [
    dict(zip(("key", "type", "start", "end", "ar", "fr"), r)) for r in [
        ("break-1", "break", "2026-10-18", "2026-10-25", "الفترة البينية الأولى", "1ère période de vacances"),
        ("unity-day", "holiday", "2026-10-31", "2026-10-31", "عيد الوحدة", "Fête de l'Unité"),
        ("green-march", "holiday", "2026-11-06", "2026-11-06", "ذكرى المسيرة الخضراء", "Marche Verte"),
        ("independence", "holiday", "2026-11-18", "2026-11-18", "عيد الاستقلال", "Fête de l'Indépendance"),
        ("break-2", "break", "2026-12-06", "2026-12-13", "الفترة البينية الثانية", "2ème période de vacances"),
        ("new-year", "holiday", "2027-01-01", "2027-01-01", "رأس السنة الميلادية", "Nouvel An"),
        ("independence-manifesto", "holiday", "2027-01-11", "2027-01-11", "ذكرى تقديم وثيقة الاستقلال", "Manifeste de l'Indépendance"),
        ("amazigh-new-year", "holiday", "2027-01-14", "2027-01-14", "رأس السنة الأمازيغية", "Nouvel An amazigh"),
        ("mid-year", "break", "2027-01-24", "2027-01-31", "عطلة منتصف السنة الدراسية", "Vacances de mi-année"),
        ("break-3", "break", "2027-03-21", "2027-03-28", "الفترة البينية الثالثة", "3ème période de vacances"),
        ("labour-day", "holiday", "2027-05-01", "2027-05-01", "عيد الشغل", "Fête du Travail"),
        ("break-4", "break", "2027-05-09", "2027-05-16", "الفترة البينية الرابعة", "4ème période de vacances"),
    ]
]


def next_break(date: Union[None, str, _dt.date] = None) -> Optional[dict]:
    if date is None:
        date = _dt.date.today()
    d = date.isoformat() if isinstance(date, _dt.date) else str(date)
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", d):
        raise ValueError("date must be YYYY-MM-DD")
    for e in CALENDAR:
        if e["start"] <= d <= e["end"]:
            return {"status": "current", **e}
        if e["start"] > d:
            return {"status": "upcoming", **e}
    return None
