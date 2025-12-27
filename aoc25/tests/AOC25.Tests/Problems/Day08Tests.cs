using AOC25.Problems;
namespace AOC25.Tests.Problems;

public class Day08Tests
{
    [Fact]
    public void ConnectionsShouldBeEqual()
    {
        // Arrange
        var junction1 = new Junction(new Vec3(1, 1, 1));
        var junction2 = new Junction(new Vec3(0, 0, 0));
        var connection1 = new Connection(junction1, junction2, junction1.Position.Distance(junction2.Position));
        var connection2 = new Connection(junction2, junction1, junction1.Position.Distance(junction2.Position));
        var connection3 = new Connection(junction1, junction2, junction1.Position.Distance(junction2.Position));

        // Act && Assert
        Assert.True(connection1.Equals(connection2));
        Assert.True(connection1.Equals(connection3));
    }
}
