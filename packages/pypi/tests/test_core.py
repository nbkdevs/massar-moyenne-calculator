import pytest

import massar_moyenne as m
from massar_moyenne.cli import run


def test_averages():
    assert m.subject_average([12, 15.5, 9]) == 12.17
    assert m.weighted_average([(14, 7), (12.5, 5), (9, 3), (16, 2)]) == 12.91
    assert m.weighted_average([("14,5", 2)]) == 14.5
    assert m.year_average(11.25, 13.5) == 12.38
    assert m.bac_average(11, 13.5, 15) == 12.63


def test_required():
    assert m.required_national(10, 8.5, 12) == {"value": 9.75, "status": "reachable"}
    assert m.required_national(12, 16, 17) == {"value": 7.5, "status": "reachable"}
    assert m.required_national(10, 19, 20) == {"value": 0.5, "status": "reachable"}
    assert m.required_national(8, 20, 20) == {"value": 0, "status": "secured"}
    assert m.required_national(18, 10, 10) == {"value": 26, "status": "impossible"}
    assert m.required_national(None, 8.5, 12)["value"] == 9.75


def test_mention():
    assert m.mention(9.99)["key"] == "ajourne"
    assert m.mention(12)["key"] == "assez_bien"
    assert m.mention(16)["ar"] == "حسن جدا"


def test_code():
    assert m.check_massar_code(" g123456789@taalim.ma ") == {
        "normalized": "G123456789", "valid": True, "problems": ["has_spaces", "has_domain", "lowercase"]}
    assert m.check_massar_code("G12345")["problems"] == ["wrong_length"]
    assert not m.check_massar_code("1234567890")["valid"]
    assert m.check_massar_code("")["problems"] == ["empty"]


def test_calendar():
    b = m.next_break("2026-12-07")
    assert (b["key"], b["status"]) == ("break-2", "current")
    assert m.next_break("2026-12-14")["key"] == "new-year"
    assert m.next_break("2027-06-01") is None


def test_errors():
    for f in (lambda: m.subject_average([]), lambda: m.subject_average([21]),
              lambda: m.weighted_average([(10, 0)]), lambda: m.bac_average(float("nan"), 1, 1)):
        with pytest.raises(ValueError):
            f()


def test_cli():
    assert "12.63/20" in run(["bac", "11", "13.5", "15"])
    assert "9.75/20" in run(["need", "8.5", "12"])
    assert "Format OK: G123456789" in run(["code", "g123456789"])
