<?php

declare(strict_types=1);

namespace WaliyeMassar\MassarMoyenne\Tests;

use InvalidArgumentException;
use PHPUnit\Framework\TestCase;
use WaliyeMassar\MassarMoyenne\Calculator as M;

final class CalculatorTest extends TestCase
{
    public function testAverages(): void
    {
        $this->assertSame(12.17, M::subjectAverage([12, 15.5, 9]));
        $this->assertSame(12.91, M::weightedAverage([[14, 7], [12.5, 5], [9, 3], [16, 2]]));
        $this->assertSame(14.5, M::weightedAverage([['14,5', 2]]));
        $this->assertSame(12.38, M::yearAverage(11.25, 13.5));
        $this->assertSame(12.63, M::bacAverage(11, 13.5, 15));
    }

    public function testRequired(): void
    {
        $this->assertEquals(['value' => 9.75, 'status' => 'reachable'], M::requiredNational(10, 8.5, 12));
        $this->assertEquals(['value' => 7.5, 'status' => 'reachable'], M::requiredNational(12, 16, 17));
        $this->assertEquals(['value' => 0.5, 'status' => 'reachable'], M::requiredNational(10, 19, 20));
        $this->assertEquals(['value' => 0, 'status' => 'secured'], M::requiredNational(8, 20, 20));
        $this->assertEquals(['value' => 26, 'status' => 'impossible'], M::requiredNational(18, 10, 10));
        $this->assertEquals(9.75, M::requiredNational(null, 8.5, 12)['value']);
    }

    public function testMention(): void
    {
        $this->assertSame('ajourne', M::mention(9.99)['key']);
        $this->assertSame('assez_bien', M::mention(12)['key']);
        $this->assertSame('حسن جدا', M::mention(16)['ar']);
    }

    public function testCode(): void
    {
        $this->assertSame(
            ['normalized' => 'G123456789', 'valid' => true, 'problems' => ['has_spaces', 'has_domain', 'lowercase']],
            M::checkMassarCode(' g123456789@taalim.ma ')
        );
        $this->assertSame(['wrong_length'], M::checkMassarCode('G12345')['problems']);
        $this->assertFalse(M::checkMassarCode('1234567890')['valid']);
        $this->assertSame(['empty'], M::checkMassarCode('')['problems']);
    }

    public function testCalendar(): void
    {
        $b = M::nextBreak('2026-12-07');
        $this->assertSame(['break-2', 'current'], [$b['key'], $b['status']]);
        $this->assertSame('new-year', M::nextBreak('2026-12-14')['key']);
        $this->assertNull(M::nextBreak('2027-06-01'));
    }

    public function testErrors(): void
    {
        foreach ([fn () => M::subjectAverage([]), fn () => M::subjectAverage([21]),
            fn () => M::weightedAverage([[10, 0]]), fn () => M::bacAverage(NAN, 1, 1)] as $f) {
            try {
                $f();
                $this->fail('expected an exception');
            } catch (InvalidArgumentException) {
                $this->addToAssertionCount(1);
            }
        }
    }
}
