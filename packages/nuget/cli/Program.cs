using System.Globalization;
using WaliyeMassar.MassarMoyenne;
using M = WaliyeMassar.MassarMoyenne.Calculator;

static decimal P(string s) => decimal.Parse(s.Replace(',', '.'), NumberStyles.Number, CultureInfo.InvariantCulture);
static string F(decimal d) => d.ToString("0.00", CultureInfo.InvariantCulture) + "/20";
static string Ml(decimal a) { var m = M.MentionFor(a); return $"{m.Fr} | {m.Ar} | {m.En}"; }

var a = args.Skip(1).ToList();
decimal target = 10m;
var ti = a.IndexOf("--target");
if (ti >= 0) { target = P(a[ti + 1]); a.RemoveRange(ti, 2); }
try
{
    Console.OutputEncoding = System.Text.Encoding.UTF8;
    string outp = (args.FirstOrDefault() ?? "") switch
    {
        "subject" => "Subject average: " + F(M.SubjectAverage(a.Select(P).ToArray())),
        "weighted" => ((Func<string>)(() =>
        {
            var v = M.WeightedAverage(a.Select(s => { var p = s.Split(':'); return (P(p[0]), p.Length > 1 ? P(p[1]) : 1m); }).ToArray());
            return $"Weighted average: {F(v)}\nMention: {Ml(v)}";
        }))(),
        "year" => ((Func<string>)(() => { var v = M.YearAverage(P(a[0]), P(a[1])); return $"Annual average: {F(v)}\nMention: {Ml(v)}"; }))(),
        "bac" => ((Func<string>)(() =>
        {
            var v = M.BacAverage(P(a[0]), P(a[1]), P(a[2]));
            return $"Bac average (50% national + 25% regional + 25% continuous): {F(v)}\nMention: {Ml(v)}";
        }))(),
        "need" => ((Func<string>)(() =>
        {
            var r = M.RequiredNational(target, P(a[0]), P(a[1]));
            var t = target.ToString("0.##", CultureInfo.InvariantCulture);
            return r.Status switch
            {
                TargetStatus.Secured => $"Target {t}/20 is already secured by the regional and continuous marks.",
                TargetStatus.Impossible => $"Target {t}/20 needs {F(r.Value)} on the national exam: not reachable.",
                _ => $"To reach {t}/20 you need at least {F(r.Value)} on the national exam.",
            };
        }))(),
        "mention" => Ml(P(a[0])),
        "code" => ((Func<string>)(() =>
        {
            var c = M.CheckMassarCode(string.Join(' ', a));
            var s = $"{(c.Valid ? "Format OK" : "Format not valid")}: {(c.Normalized.Length == 0 ? "(empty)" : c.Normalized)}";
            if (c.Problems.Count > 0) s += "\nNotes: " + string.Join(", ", c.Problems);
            return s + "\nFormat check only; it cannot tell whether a code exists.";
        }))(),
        "holidays" => ((Func<string>)(() =>
        {
            var b = M.NextBreak(a.Count > 0 ? DateOnly.ParseExact(a[0], "yyyy-MM-dd", CultureInfo.InvariantCulture) : null);
            return b is null ? "No more breaks in the 2026-2027 calendar."
                : $"{(b.Current ? "Now" : "Next")}: {b.Entry.Fr} | {b.Entry.Ar} ({b.Entry.Start} to {b.Entry.End})";
        }))(),
        _ => "massar-moyenne: unofficial Moroccan grade (moyenne) calculator. Offline.\n" +
             "Commands: subject, weighted g:c..., year s1 s2, bac N R C, need R C [--target T], mention avg, code CODE, holidays [date]\n" +
             "Not affiliated with the Ministry of National Education. Never type a password here.",
    };
    Console.WriteLine(outp);
}
catch (Exception e) when (e is ArgumentException or FormatException or ArgumentOutOfRangeException)
{
    Console.Error.WriteLine("Error: " + e.Message);
    return 1;
}
return 0;
