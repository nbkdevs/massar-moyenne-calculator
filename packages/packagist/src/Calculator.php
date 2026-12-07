<?php

declare(strict_types=1);

namespace WaliyeMassar\MassarMoyenne;

use InvalidArgumentException;

/**
 * Unofficial Moroccan grade (moyenne) calculator. Offline; see packages/SPEC.md.
 * Not affiliated with the Ministry of National Education.
 */
final class Calculator
{
    public const MAX = 2000;

    public const MENTIONS = [
        ['key' => 'ajourne', 'min' => 0, 'fr' => 'Non admis', 'ar' => 'غير ناجح', 'en' => 'Not passed'],
        ['key' => 'passable', 'min' => 10, 'fr' => 'Passable', 'ar' => 'مقبول', 'en' => 'Pass'],
        ['key' => 'assez_bien', 'min' => 12, 'fr' => 'Assez bien', 'ar' => 'مستحسن', 'en' => 'Fairly good'],
        ['key' => 'bien', 'min' => 14, 'fr' => 'Bien', 'ar' => 'حسن', 'en' => 'Good'],
        ['key' => 'tres_bien', 'min' => 16, 'fr' => 'Très bien', 'ar' => 'حسن جدا', 'en' => 'Very good'],
    ];

    private const CAL = [
        ['break-1', 'break', '2026-10-18', '2026-10-25', 'الفترة البينية الأولى', '1ère période de vacances'],
        ['unity-day', 'holiday', '2026-10-31', '2026-10-31', 'عيد الوحدة', "Fête de l'Unité"],
        ['green-march', 'holiday', '2026-11-06', '2026-11-06', 'ذكرى المسيرة الخضراء', 'Marche Verte'],
        ['independence', 'holiday', '2026-11-18', '2026-11-18', 'عيد الاستقلال', "Fête de l'Indépendance"],
        ['break-2', 'break', '2026-12-06', '2026-12-13', 'الفترة البينية الثانية', '2ème période de vacances'],
        ['new-year', 'holiday', '2027-01-01', '2027-01-01', 'رأس السنة الميلادية', 'Nouvel An'],
        ['independence-manifesto', 'holiday', '2027-01-11', '2027-01-11', 'ذكرى تقديم وثيقة الاستقلال', "Manifeste de l'Indépendance"],
        ['amazigh-new-year', 'holiday', '2027-01-14', '2027-01-14', 'رأس السنة الأمازيغية', 'Nouvel An amazigh'],
        ['mid-year', 'break', '2027-01-24', '2027-01-31', 'عطلة منتصف السنة الدراسية', 'Vacances de mi-année'],
        ['break-3', 'break', '2027-03-21', '2027-03-28', 'الفترة البينية الثالثة', '3ème période de vacances'],
        ['labour-day', 'holiday', '2027-05-01', '2027-05-01', 'عيد الشغل', 'Fête du Travail'],
        ['break-4', 'break', '2027-05-09', '2027-05-16', 'الفترة البينية الرابعة', '4ème période de vacances'],
    ];

    /** @return list<array{key:string,type:string,start:string,end:string,ar:string,fr:string}> */
    public static function calendar(): array
    {
        return array_map(
            fn (array $r) => array_combine(['key', 'type', 'start', 'end', 'ar', 'fr'], $r),
            self::CAL
        );
    }

    private static function hundredths(mixed $x, string $what): int
    {
        if (is_string($x) && trim($x) !== '' && is_numeric(str_replace(',', '.', trim($x)))) {
            $x = (float) str_replace(',', '.', trim($x));
        }
        if (!is_int($x) && !is_float($x) || !is_finite((float) $x)) {
            throw new InvalidArgumentException("$what must be a finite number");
        }
        return (int) floor($x * 100 + 0.5 + 1e-9);
    }

    private static function grade(mixed $x): int
    {
        $g = self::hundredths($x, 'grade');
        if ($g < 0 || $g > self::MAX) {
            throw new InvalidArgumentException('grade must be between 0 and 20');
        }
        return $g;
    }

    private static function coef(mixed $x): int
    {
        $c = self::hundredths($x, 'coefficient');
        if ($c <= 0) {
            throw new InvalidArgumentException('coefficient must be greater than 0');
        }
        return $c;
    }

    private static function divHalfUp(int $n, int $d): int
    {
        return intdiv(2 * $n + $d, 2 * $d);
    }

    private static function divCeil(int $n, int $d): int
    {
        return $n <= 0 ? -intdiv(-$n, $d) : intdiv($n + $d - 1, $d);
    }

    /** @param list<int|float|string> $marks */
    public static function subjectAverage(array $marks): float
    {
        if ($marks === []) {
            throw new InvalidArgumentException('at least one mark is required');
        }
        $s = 0;
        foreach ($marks as $m) {
            $s += self::grade($m);
        }
        return self::divHalfUp($s, count($marks)) / 100;
    }

    /** @param list<array{0:int|float|string,1:int|float|string}> $items grade, coefficient pairs */
    public static function weightedAverage(array $items): float
    {
        if ($items === []) {
            throw new InvalidArgumentException('at least one subject is required');
        }
        $num = 0;
        $den = 0;
        foreach ($items as [$g, $c]) {
            $gg = self::grade($g);
            $cc = self::coef($c);
            $num += $gg * $cc;
            $den += $cc;
        }
        return self::divHalfUp($num, $den) / 100;
    }

    public static function yearAverage(mixed $s1, mixed $s2): float
    {
        return self::divHalfUp(self::grade($s1) + self::grade($s2), 2) / 100;
    }

    public static function bacAverage(mixed $national, mixed $regional, mixed $continuous): float
    {
        return self::divHalfUp(2 * self::grade($national) + self::grade($regional) + self::grade($continuous), 4) / 100;
    }

    /** @return array{value:float|int,status:string} */
    public static function requiredNational(mixed $target, mixed $regional, mixed $continuous): array
    {
        $n = self::divCeil(4 * self::grade($target ?? 10) - self::grade($regional) - self::grade($continuous), 2);
        if ($n <= 0) {
            return ['value' => 0, 'status' => 'secured'];
        }
        return ['value' => $n / 100, 'status' => $n > self::MAX ? 'impossible' : 'reachable'];
    }

    /** @return array{key:string,fr:string,ar:string,en:string} */
    public static function mention(mixed $average): array
    {
        $g = self::grade($average);
        $m = self::MENTIONS[0];
        foreach (self::MENTIONS as $x) {
            if ($g >= $x['min'] * 100) {
                $m = $x;
            }
        }
        unset($m['min']);
        return $m;
    }

    public static function normalizeMassarCode(string $text): string
    {
        return strtoupper((string) preg_replace('/@taalim\.ma$/i', '', (string) preg_replace('/\s+/u', '', $text)));
    }

    /** @return array{normalized:string,valid:bool,problems:list<string>} */
    public static function checkMassarCode(string $text): array
    {
        $normalized = self::normalizeMassarCode($text);
        if ($normalized === '') {
            return ['normalized' => '', 'valid' => false, 'problems' => ['empty']];
        }
        $p = [];
        if (preg_match('/\s/u', $text)) {
            $p[] = 'has_spaces';
        }
        if (preg_match('/@taalim\.ma\s*$/i', trim($text))) {
            $p[] = 'has_domain';
        }
        $bare = (string) preg_replace('/@taalim\.ma$/i', '', (string) preg_replace('/\s+/u', '', $text));
        if ($bare !== strtoupper($bare)) {
            $p[] = 'lowercase';
        }
        if (!preg_match('/^[A-Z]/', $normalized)) {
            $p[] = 'first_not_letter';
        }
        if (strlen($normalized) !== 10) {
            $p[] = 'wrong_length';
        }
        if (preg_match('/[^0-9]/', substr($normalized, 1))) {
            $p[] = 'non_digit';
        }
        return ['normalized' => $normalized, 'valid' => (bool) preg_match('/^[A-Z][0-9]{9}$/', $normalized), 'problems' => $p];
    }

    /** @return array<string,string>|null */
    public static function nextBreak(?string $date = null): ?array
    {
        $d = $date ?? date('Y-m-d');
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $d)) {
            throw new InvalidArgumentException('date must be YYYY-MM-DD');
        }
        foreach (self::calendar() as $e) {
            if ($d >= $e['start'] && $d <= $e['end']) {
                return ['status' => 'current'] + $e;
            }
            if ($e['start'] > $d) {
                return ['status' => 'upcoming'] + $e;
            }
        }
        return null;
    }
}
