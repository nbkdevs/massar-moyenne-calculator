using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace WaliyeMassar.MassarMoyenne;

/// <summary>Whether a target is reachable.</summary>
public enum TargetStatus { Secured, Reachable, Impossible }

public sealed record Required(decimal Value, TargetStatus Status);
public sealed record Mention(string Key, int Min, string Fr, string Ar, string En);
public sealed record CodeCheck(string Normalized, bool Valid, IReadOnlyList<string> Problems);
public sealed record CalendarEntry(string Key, string Type, string Start, string End, string Ar, string Fr);
public sealed record BreakResult(bool Current, CalendarEntry Entry);

/// <summary>
/// Unofficial Moroccan grade (moyenne) calculator. Offline; never connects to a server.
/// Not affiliated with the Ministry of National Education. See packages/SPEC.md.
/// </summary>
public static class Calculator
{
    const long Max = 2000;

    public static readonly IReadOnlyList<Mention> Mentions = new[]
    {
        new Mention("ajourne", 0, "Non admis", "غير ناجح", "Not passed"),
        new Mention("passable", 10, "Passable", "مقبول", "Pass"),
        new Mention("assez_bien", 12, "Assez bien", "مستحسن", "Fairly good"),
        new Mention("bien", 14, "Bien", "حسن", "Good"),
        new Mention("tres_bien", 16, "Très bien", "حسن جدا", "Very good"),
    };

    public static readonly IReadOnlyList<CalendarEntry> Calendar = new[]
    {
        new CalendarEntry("break-1", "break", "2026-10-18", "2026-10-25", "الفترة البينية الأولى", "1ère période de vacances"),
        new CalendarEntry("unity-day", "holiday", "2026-10-31", "2026-10-31", "عيد الوحدة", "Fête de l'Unité"),
        new CalendarEntry("green-march", "holiday", "2026-11-06", "2026-11-06", "ذكرى المسيرة الخضراء", "Marche Verte"),
        new CalendarEntry("independence", "holiday", "2026-11-18", "2026-11-18", "عيد الاستقلال", "Fête de l'Indépendance"),
        new CalendarEntry("break-2", "break", "2026-12-06", "2026-12-13", "الفترة البينية الثانية", "2ème période de vacances"),
        new CalendarEntry("new-year", "holiday", "2027-01-01", "2027-01-01", "رأس السنة الميلادية", "Nouvel An"),
        new CalendarEntry("independence-manifesto", "holiday", "2027-01-11", "2027-01-11", "ذكرى تقديم وثيقة الاستقلال", "Manifeste de l'Indépendance"),
        new CalendarEntry("amazigh-new-year", "holiday", "2027-01-14", "2027-01-14", "رأس السنة الأمازيغية", "Nouvel An amazigh"),
        new CalendarEntry("mid-year", "break", "2027-01-24", "2027-01-31", "عطلة منتصف السنة الدراسية", "Vacances de mi-année"),
        new CalendarEntry("break-3", "break", "2027-03-21", "2027-03-28", "الفترة البينية الثالثة", "3ème période de vacances"),
        new CalendarEntry("labour-day", "holiday", "2027-05-01", "2027-05-01", "عيد الشغل", "Fête du Travail"),
        new CalendarEntry("break-4", "break", "2027-05-09", "2027-05-16", "الفترة البينية الرابعة", "4ème période de vacances"),
    };

    static long Hundredths(decimal x) => (long)Math.Floor(x * 100m + 0.5m);

    static long Grade(decimal x)
    {
        var g = Hundredths(x);
        if (g < 0 || g > Max) throw new ArgumentOutOfRangeException(nameof(x), "grade must be between 0 and 20");
        return g;
    }

    static long Coef(decimal x)
    {
        var c = Hundredths(x);
        if (c <= 0) throw new ArgumentOutOfRangeException(nameof(x), "coefficient must be greater than 0");
        return c;
    }

    static long DivHalfUp(long n, long d) => (long)Math.Floor((2m * n + d) / (2m * d));
    static long DivCeil(long n, long d) => (long)Math.Ceiling((decimal)n / d);
    static decimal Out(long h) => h / 100m;

    /// <summary>Mean of one subject's tests.</summary>
    public static decimal SubjectAverage(IReadOnlyCollection<decimal> marks)
    {
        if (marks.Count == 0) throw new ArgumentException("at least one mark is required");
        return Out(DivHalfUp(marks.Sum(Grade), marks.Count));
    }

    /// <summary>Weighted average of (grade, coefficient) pairs.</summary>
    public static decimal WeightedAverage(IReadOnlyCollection<(decimal Grade, decimal Coef)> items)
    {
        if (items.Count == 0) throw new ArgumentException("at least one subject is required");
        long num = 0, den = 0;
        foreach (var (g, c) in items)
        {
            var gg = Grade(g); var cc = Coef(c);
            num += gg * cc; den += cc;
        }
        return Out(DivHalfUp(num, den));
    }

    /// <summary>Annual average of two semesters.</summary>
    public static decimal YearAverage(decimal s1, decimal s2) => Out(DivHalfUp(Grade(s1) + Grade(s2), 2));

    /// <summary>Bac average: 50% national + 25% regional + 25% continuous assessment.</summary>
    public static decimal BacAverage(decimal national, decimal regional, decimal continuous) =>
        Out(DivHalfUp(2 * Grade(national) + Grade(regional) + Grade(continuous), 4));

    /// <summary>Smallest national-exam average that reaches the target (default 10).</summary>
    public static Required RequiredNational(decimal? target, decimal regional, decimal continuous)
    {
        var n = DivCeil(4 * Grade(target ?? 10m) - Grade(regional) - Grade(continuous), 2);
        if (n <= 0) return new Required(0m, TargetStatus.Secured);
        return new Required(Out(n), n > Max ? TargetStatus.Impossible : TargetStatus.Reachable);
    }

    /// <summary>Mention for an average.</summary>
    public static Mention MentionFor(decimal average)
    {
        var g = Grade(average);
        return Mentions.Last(m => g >= m.Min * 100);
    }

    static readonly Regex Ws = new(@"\s+");
    static readonly Regex Domain = new("@taalim\\.ma$", RegexOptions.IgnoreCase);

    /// <summary>Trim, drop whitespace and a trailing @taalim.ma, upper-case.</summary>
    public static string NormalizeMassarCode(string? text) =>
        Domain.Replace(Ws.Replace(text ?? "", ""), "").ToUpperInvariant();

    /// <summary>Offline format check: one Latin letter followed by 9 digits. Cannot tell whether a code exists.</summary>
    public static CodeCheck CheckMassarCode(string? text)
    {
        var raw = text ?? "";
        var n = NormalizeMassarCode(raw);
        if (n.Length == 0) return new CodeCheck("", false, new[] { "empty" });
        var p = new List<string>();
        if (Regex.IsMatch(raw, @"\s")) p.Add("has_spaces");
        if (Regex.IsMatch(raw.Trim(), @"@taalim\.ma\s*$", RegexOptions.IgnoreCase)) p.Add("has_domain");
        var bare = Domain.Replace(Ws.Replace(raw, ""), "");
        if (bare != bare.ToUpperInvariant()) p.Add("lowercase");
        if (!Regex.IsMatch(n, "^[A-Z]")) p.Add("first_not_letter");
        if (n.Length != 10) p.Add("wrong_length");
        if (Regex.IsMatch(n[1..], "[^0-9]")) p.Add("non_digit");
        return new CodeCheck(n, Regex.IsMatch(n, "^[A-Z][0-9]{9}$"), p);
    }

    /// <summary>The entry containing the date (Current) or the first one after it; null when the year is over.</summary>
    public static BreakResult? NextBreak(DateOnly? date = null)
    {
        var d = (date ?? DateOnly.FromDateTime(DateTime.Today)).ToString("yyyy-MM-dd");
        foreach (var e in Calendar)
        {
            if (string.CompareOrdinal(d, e.Start) >= 0 && string.CompareOrdinal(d, e.End) <= 0) return new BreakResult(true, e);
            if (string.CompareOrdinal(e.Start, d) > 0) return new BreakResult(false, e);
        }
        return null;
    }
}
