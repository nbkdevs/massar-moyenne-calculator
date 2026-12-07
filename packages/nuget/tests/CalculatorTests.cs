using WaliyeMassar.MassarMoyenne;
using Xunit;
using M = WaliyeMassar.MassarMoyenne.Calculator;

public class CalculatorTests
{
    [Fact]
    public void Averages()
    {
        Assert.Equal(12.17m, M.SubjectAverage(new[] { 12m, 15.5m, 9m }));
        Assert.Equal(12.91m, M.WeightedAverage(new[] { (14m, 7m), (12.5m, 5m), (9m, 3m), (16m, 2m) }));
        Assert.Equal(12.38m, M.YearAverage(11.25m, 13.5m));
        Assert.Equal(12.63m, M.BacAverage(11m, 13.5m, 15m));
    }

    [Fact]
    public void RequiredNational()
    {
        Assert.Equal(new Required(9.75m, TargetStatus.Reachable), M.RequiredNational(10m, 8.5m, 12m));
        Assert.Equal(7.5m, M.RequiredNational(12m, 16m, 17m).Value);
        Assert.Equal(0.5m, M.RequiredNational(10m, 19m, 20m).Value);
        Assert.Equal(TargetStatus.Secured, M.RequiredNational(8m, 20m, 20m).Status);
        Assert.Equal(new Required(26m, TargetStatus.Impossible), M.RequiredNational(18m, 10m, 10m));
        Assert.Equal(9.75m, M.RequiredNational(null, 8.5m, 12m).Value);
    }

    [Fact]
    public void Mentions()
    {
        Assert.Equal("ajourne", M.MentionFor(9.99m).Key);
        Assert.Equal("assez_bien", M.MentionFor(12m).Key);
        Assert.Equal("حسن جدا", M.MentionFor(16m).Ar);
    }

    [Fact]
    public void MassarCode()
    {
        var c = M.CheckMassarCode(" g123456789@taalim.ma ");
        Assert.Equal("G123456789", c.Normalized);
        Assert.True(c.Valid);
        Assert.Equal(new[] { "has_spaces", "has_domain", "lowercase" }, c.Problems);
        Assert.Equal(new[] { "wrong_length" }, M.CheckMassarCode("G12345").Problems);
        Assert.False(M.CheckMassarCode("1234567890").Valid);
        Assert.Equal(new[] { "empty" }, M.CheckMassarCode("").Problems);
    }

    [Fact]
    public void CalendarLookups()
    {
        var b = M.NextBreak(new DateOnly(2026, 12, 7))!;
        Assert.True(b.Current);
        Assert.Equal("break-2", b.Entry.Key);
        Assert.Equal("new-year", M.NextBreak(new DateOnly(2026, 12, 14))!.Entry.Key);
        Assert.Null(M.NextBreak(new DateOnly(2027, 6, 1)));
    }

    [Fact]
    public void Errors()
    {
        Assert.ThrowsAny<ArgumentException>(() => M.SubjectAverage(Array.Empty<decimal>()));
        Assert.ThrowsAny<ArgumentException>(() => M.SubjectAverage(new[] { 21m }));
        Assert.ThrowsAny<ArgumentException>(() => M.WeightedAverage(new[] { (10m, 0m) }));
    }
}
