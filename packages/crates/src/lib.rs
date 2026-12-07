//! # massar-moyenne
//!
//! Unofficial Moroccan grade (moyenne) calculator: subject and weighted averages out of 20, the
//! baccalaureate average (50% national, 25% regional, 25% continuous assessment), the national-exam
//! mark still needed, mentions, an offline Code Massar format check and the 2026-2027 school calendar.
//!
//! Guides to the Massar platform: [massar](https://waliyemassar.com/).
//! Not affiliated with the Ministry of National Education; nothing here connects to a server.
//!
//! ```
//! use massar_moyenne::*;
//! assert_eq!(bac_average(11.0, 13.5, 15.0).unwrap(), 12.63);
//! let r = required_national(Some(10.0), 8.5, 12.0).unwrap();
//! assert_eq!((r.value, r.status), (9.75, Status::Reachable));
//! assert!(check_massar_code(" g123456789@taalim.ma ").valid);
//! ```

use std::fmt;

const MAX: i64 = 2000;

/// Input error.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Error(pub String);
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}
impl std::error::Error for Error {}
type R<T> = Result<T, Error>;

fn hundredths(x: f64, what: &str) -> R<i64> {
    if !x.is_finite() {
        return Err(Error(format!("{what} must be a finite number")));
    }
    Ok((x * 100.0 + 0.5 + 1e-9).floor() as i64)
}
fn grade(x: f64) -> R<i64> {
    let g = hundredths(x, "grade")?;
    if !(0..=MAX).contains(&g) {
        return Err(Error("grade must be between 0 and 20".into()));
    }
    Ok(g)
}
fn coef(x: f64) -> R<i64> {
    let c = hundredths(x, "coefficient")?;
    if c <= 0 {
        return Err(Error("coefficient must be greater than 0".into()));
    }
    Ok(c)
}
fn div_half_up(n: i64, d: i64) -> i64 {
    (2 * n + d).div_euclid(2 * d)
}
fn div_ceil(n: i64, d: i64) -> i64 {
    -((-n).div_euclid(d))
}
fn out(h: i64) -> f64 {
    h as f64 / 100.0
}

/// Mean of one subject's tests.
pub fn subject_average(marks: &[f64]) -> R<f64> {
    if marks.is_empty() {
        return Err(Error("at least one mark is required".into()));
    }
    let mut s = 0;
    for &m in marks {
        s += grade(m)?;
    }
    Ok(out(div_half_up(s, marks.len() as i64)))
}

/// Weighted average of `(grade, coefficient)` pairs.
pub fn weighted_average(items: &[(f64, f64)]) -> R<f64> {
    if items.is_empty() {
        return Err(Error("at least one subject is required".into()));
    }
    let (mut num, mut den) = (0i64, 0i64);
    for &(g, c) in items {
        let (g, c) = (grade(g)?, coef(c)?);
        num += g * c;
        den += c;
    }
    Ok(out(div_half_up(num, den)))
}

/// Annual average of two semesters.
pub fn year_average(s1: f64, s2: f64) -> R<f64> {
    Ok(out(div_half_up(grade(s1)? + grade(s2)?, 2)))
}

/// Bac average: 50% national + 25% regional + 25% continuous assessment.
pub fn bac_average(national: f64, regional: f64, continuous: f64) -> R<f64> {
    Ok(out(div_half_up(2 * grade(national)? + grade(regional)? + grade(continuous)?, 4)))
}

/// Whether a target is reachable.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Status {
    Secured,
    Reachable,
    Impossible,
}
impl Status {
    pub fn as_str(&self) -> &'static str {
        match self {
            Status::Secured => "secured",
            Status::Reachable => "reachable",
            Status::Impossible => "impossible",
        }
    }
}

/// Result of [`required_national`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Required {
    pub value: f64,
    pub status: Status,
}

/// Smallest national-exam average that reaches `target` (default 10).
pub fn required_national(target: Option<f64>, regional: f64, continuous: f64) -> R<Required> {
    let n = div_ceil(4 * grade(target.unwrap_or(10.0))? - grade(regional)? - grade(continuous)?, 2);
    Ok(if n <= 0 {
        Required { value: 0.0, status: Status::Secured }
    } else if n > MAX {
        Required { value: out(n), status: Status::Impossible }
    } else {
        Required { value: out(n), status: Status::Reachable }
    })
}

/// A mention with French, Arabic and English labels.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Mention {
    pub key: &'static str,
    pub min: i64,
    pub fr: &'static str,
    pub ar: &'static str,
    pub en: &'static str,
}

pub const MENTIONS: [Mention; 5] = [
    Mention { key: "ajourne", min: 0, fr: "Non admis", ar: "غير ناجح", en: "Not passed" },
    Mention { key: "passable", min: 10, fr: "Passable", ar: "مقبول", en: "Pass" },
    Mention { key: "assez_bien", min: 12, fr: "Assez bien", ar: "مستحسن", en: "Fairly good" },
    Mention { key: "bien", min: 14, fr: "Bien", ar: "حسن", en: "Good" },
    Mention { key: "tres_bien", min: 16, fr: "Très bien", ar: "حسن جدا", en: "Very good" },
];

/// Mention for an average.
pub fn mention(average: f64) -> R<Mention> {
    let g = grade(average)?;
    Ok(*MENTIONS.iter().rev().find(|m| g >= m.min * 100).unwrap())
}

fn strip_domain(s: &str) -> &str {
    let l = s.len();
    if l >= 10 && s.is_char_boundary(l - 10) && s[l - 10..].eq_ignore_ascii_case("@taalim.ma") {
        &s[..l - 10]
    } else {
        s
    }
}

/// Trim, drop whitespace and a trailing `@taalim.ma`, upper-case.
pub fn normalize_massar_code(text: &str) -> String {
    let compact: String = text.chars().filter(|c| !c.is_whitespace()).collect();
    strip_domain(&compact).to_uppercase()
}

/// Result of [`check_massar_code`].
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CodeCheck {
    pub normalized: String,
    pub valid: bool,
    pub problems: Vec<&'static str>,
}

/// Offline format check: one Latin letter followed by 9 digits. Cannot tell whether a code exists.
pub fn check_massar_code(text: &str) -> CodeCheck {
    let normalized = normalize_massar_code(text);
    if normalized.is_empty() {
        return CodeCheck { normalized, valid: false, problems: vec!["empty"] };
    }
    let mut p = Vec::new();
    if text.chars().any(char::is_whitespace) {
        p.push("has_spaces");
    }
    let t = text.trim();
    if t.len() >= 10 && t.is_char_boundary(t.len() - 10) && t[t.len() - 10..].eq_ignore_ascii_case("@taalim.ma") {
        p.push("has_domain");
    }
    let compact: String = text.chars().filter(|c| !c.is_whitespace()).collect();
    let bare = strip_domain(&compact);
    if bare != bare.to_uppercase() {
        p.push("lowercase");
    }
    let chars: Vec<char> = normalized.chars().collect();
    if !chars[0].is_ascii_uppercase() {
        p.push("first_not_letter");
    }
    if chars.len() != 10 {
        p.push("wrong_length");
    }
    if chars[1..].iter().any(|c| !c.is_ascii_digit()) {
        p.push("non_digit");
    }
    let valid = chars.len() == 10 && chars[0].is_ascii_uppercase() && chars[1..].iter().all(|c| c.is_ascii_digit());
    CodeCheck { normalized, valid, problems: p }
}

/// One calendar entry (dates are ISO `YYYY-MM-DD`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Entry {
    pub key: &'static str,
    pub kind: &'static str,
    pub start: &'static str,
    pub end: &'static str,
    pub ar: &'static str,
    pub fr: &'static str,
}

macro_rules! e {
    ($k:expr, $t:expr, $s:expr, $e:expr, $ar:expr, $fr:expr) => {
        Entry { key: $k, kind: $t, start: $s, end: $e, ar: $ar, fr: $fr }
    };
}

/// School breaks and national holidays 2026-2027.
pub const CALENDAR: [Entry; 12] = [
    e!("break-1", "break", "2026-10-18", "2026-10-25", "الفترة البينية الأولى", "1ère période de vacances"),
    e!("unity-day", "holiday", "2026-10-31", "2026-10-31", "عيد الوحدة", "Fête de l'Unité"),
    e!("green-march", "holiday", "2026-11-06", "2026-11-06", "ذكرى المسيرة الخضراء", "Marche Verte"),
    e!("independence", "holiday", "2026-11-18", "2026-11-18", "عيد الاستقلال", "Fête de l'Indépendance"),
    e!("break-2", "break", "2026-12-06", "2026-12-13", "الفترة البينية الثانية", "2ème période de vacances"),
    e!("new-year", "holiday", "2027-01-01", "2027-01-01", "رأس السنة الميلادية", "Nouvel An"),
    e!("independence-manifesto", "holiday", "2027-01-11", "2027-01-11", "ذكرى تقديم وثيقة الاستقلال", "Manifeste de l'Indépendance"),
    e!("amazigh-new-year", "holiday", "2027-01-14", "2027-01-14", "رأس السنة الأمازيغية", "Nouvel An amazigh"),
    e!("mid-year", "break", "2027-01-24", "2027-01-31", "عطلة منتصف السنة الدراسية", "Vacances de mi-année"),
    e!("break-3", "break", "2027-03-21", "2027-03-28", "الفترة البينية الثالثة", "3ème période de vacances"),
    e!("labour-day", "holiday", "2027-05-01", "2027-05-01", "عيد الشغل", "Fête du Travail"),
    e!("break-4", "break", "2027-05-09", "2027-05-16", "الفترة البينية الرابعة", "4ème période de vacances"),
];

/// The entry containing `date` (`true` = current) or the next one after it.
pub fn next_break(date: &str) -> R<Option<(bool, Entry)>> {
    let ok = date.len() == 10
        && date.bytes().enumerate().all(|(i, b)| if i == 4 || i == 7 { b == b'-' } else { b.is_ascii_digit() });
    if !ok {
        return Err(Error("date must be YYYY-MM-DD".into()));
    }
    for e in CALENDAR {
        if date >= e.start && date <= e.end {
            return Ok(Some((true, e)));
        }
        if e.start > date {
            return Ok(Some((false, e)));
        }
    }
    Ok(None)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn averages() {
        assert_eq!(subject_average(&[12.0, 15.5, 9.0]).unwrap(), 12.17);
        assert_eq!(weighted_average(&[(14.0, 7.0), (12.5, 5.0), (9.0, 3.0), (16.0, 2.0)]).unwrap(), 12.91);
        assert_eq!(year_average(11.25, 13.5).unwrap(), 12.38);
        assert_eq!(bac_average(11.0, 13.5, 15.0).unwrap(), 12.63);
    }
    #[test]
    fn required() {
        let r = |t, a, b| required_national(Some(t), a, b).unwrap();
        assert_eq!(r(10.0, 8.5, 12.0), Required { value: 9.75, status: Status::Reachable });
        assert_eq!(r(12.0, 16.0, 17.0).value, 7.5);
        assert_eq!(r(10.0, 19.0, 20.0).value, 0.5);
        assert_eq!(r(8.0, 20.0, 20.0), Required { value: 0.0, status: Status::Secured });
        assert_eq!(r(18.0, 10.0, 10.0), Required { value: 26.0, status: Status::Impossible });
    }
    #[test]
    fn mentions() {
        assert_eq!(mention(9.99).unwrap().key, "ajourne");
        assert_eq!(mention(12.0).unwrap().key, "assez_bien");
        assert_eq!(mention(16.0).unwrap().ar, "حسن جدا");
    }
    #[test]
    fn code() {
        let c = check_massar_code(" g123456789@taalim.ma ");
        assert_eq!(c.normalized, "G123456789");
        assert!(c.valid);
        assert_eq!(c.problems, vec!["has_spaces", "has_domain", "lowercase"]);
        assert_eq!(check_massar_code("G12345").problems, vec!["wrong_length"]);
        assert!(!check_massar_code("1234567890").valid);
        assert_eq!(check_massar_code("").problems, vec!["empty"]);
    }
    #[test]
    fn calendar() {
        let (cur, e) = next_break("2026-12-07").unwrap().unwrap();
        assert!(cur);
        assert_eq!(e.key, "break-2");
        assert_eq!(next_break("2026-12-14").unwrap().unwrap().1.key, "new-year");
        assert!(next_break("2027-06-01").unwrap().is_none());
    }
    #[test]
    fn errors() {
        assert!(subject_average(&[]).is_err());
        assert!(subject_average(&[21.0]).is_err());
        assert!(weighted_average(&[(10.0, 0.0)]).is_err());
        assert!(bac_average(f64::NAN, 1.0, 1.0).is_err());
    }
}
