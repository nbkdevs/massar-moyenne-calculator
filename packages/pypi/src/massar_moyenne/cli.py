"""Command line: massar-moyenne bac 11 13.5 15"""
import sys

from . import core

HELP = """massar-moyenne: unofficial Moroccan grade (moyenne) calculator. Offline.

  massar-moyenne subject 12 15.5 9            mean of one subject's tests
  massar-moyenne weighted 14:7 12.5:5 9:3     weighted average, grade:coefficient
  massar-moyenne year 11.25 13.5              annual average from two semesters
  massar-moyenne bac 11 13.5 15               bac average: national regional continuous
  massar-moyenne need 8.5 12 [--target 12]    national-exam average you still need
  massar-moyenne mention 14.2                 mention for an average
  massar-moyenne code G123456789              check a Code Massar format (never sent anywhere)
  massar-moyenne holidays [YYYY-MM-DD]        current or next school break 2026-2027

Not affiliated with the Ministry of National Education. Never type a password here."""


def _m(avg):
    x = core.mention(avg)
    return f"{x['fr']} | {x['ar']} | {x['en']}"


def run(argv):
    if not argv:
        return HELP
    cmd, rest = argv[0], list(argv[1:])
    target = 10.0
    if "--target" in rest:
        i = rest.index("--target")
        target = float(rest[i + 1])
        del rest[i:i + 2]
    if cmd == "subject":
        return f"Subject average: {core.subject_average(rest):.2f}/20"
    if cmd == "weighted":
        items = [(s.split(":") + ["1"])[:2] for s in rest]
        a = core.weighted_average(items)
        return f"Weighted average: {a:.2f}/20\nMention: {_m(a)}"
    if cmd == "year":
        a = core.year_average(rest[0], rest[1])
        return f"Annual average: {a:.2f}/20\nMention: {_m(a)}"
    if cmd == "bac":
        a = core.bac_average(rest[0], rest[1], rest[2])
        return f"Bac average (50% national + 25% regional + 25% continuous): {a:.2f}/20\nMention: {_m(a)}"
    if cmd == "need":
        r = core.required_national(target, rest[0], rest[1])
        if r["status"] == "secured":
            return f"Target {target:g}/20 is already secured by the regional and continuous marks."
        if r["status"] == "impossible":
            return f"Target {target:g}/20 needs {r['value']:.2f}/20 on the national exam: not reachable."
        return f"To reach {target:g}/20 you need at least {r['value']:.2f}/20 on the national exam."
    if cmd == "mention":
        return _m(rest[0])
    if cmd == "code":
        r = core.check_massar_code(" ".join(rest))
        s = f"{'Format OK' if r['valid'] else 'Format not valid'}: {r['normalized'] or '(empty)'}"
        if r["problems"]:
            s += "\nNotes: " + ", ".join(r["problems"])
        return s + "\nFormat check only; it cannot tell whether a code exists."
    if cmd == "holidays":
        b = core.next_break(rest[0] if rest else None)
        if not b:
            return "No more breaks in the 2026-2027 calendar."
        return f"{'Now' if b['status'] == 'current' else 'Next'}: {b['fr']} | {b['ar']} ({b['start']} to {b['end']})"
    return HELP


def main(argv=None):
    try:
        print(run(sys.argv[1:] if argv is None else argv))
    except (ValueError, IndexError) as e:
        print(f"Error: {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
