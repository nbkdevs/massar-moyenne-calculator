"""massar-moyenne: unofficial Moroccan grade (moyenne) calculator. Offline, no network."""
from .core import (CALENDAR, MENTIONS, bac_average, check_massar_code, mention, next_break,
                   normalize_massar_code, required_national, subject_average, weighted_average,
                   year_average)

__version__ = "1.0.0"
__all__ = ["CALENDAR", "MENTIONS", "bac_average", "check_massar_code", "mention", "next_break",
           "normalize_massar_code", "required_national", "subject_average", "weighted_average",
           "year_average"]
