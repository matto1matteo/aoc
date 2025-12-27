namespace AOC25.Problems;

public class Day08
    : Daily
{
    private readonly string fileName;
    private readonly List<Junction> junctions = [];

    public Day08(string fileName)
    {
        this.fileName = fileName;
    }

    public void GetJunctions()
    {
        using var reader = new StreamReader(File.OpenRead(fileName));

        var line = reader.ReadLine();
        while (line is not null)
        {
            var coords = line.Split(",").Select(c => int.Parse(c)).ToArray();
            junctions.Add(new(new(coords[0], coords[1], coords[2])));
            line = reader.ReadLine();
        }
    }
    /// <summary>
    /// For each junction, compute the list of unique connections
    /// </summary>
    /// <returns></returns>
    public List<Connection> ComputeConnections()
    {
        List<Connection> connections = [];
        foreach (var junction in junctions)
        {
            foreach (var dest in junctions.Where(dest => dest != junction))
            {
                var connection = new Connection(junction, dest, junction.Position.Distance(dest.Position));
                var inversed = new Connection(dest, junction, junction.Position.Distance(dest.Position));
                if (connections.Contains(connection) || connections.Contains(inversed))
                {
                    continue;
                }
                connections.Add(connection);
            }
        }

        return connections;
    }

    public string FirstSolution()
    {
        GetJunctions();
        var connections = ComputeConnections();

        // Create the list of unitary circuits
        var circuits = junctions.Select(j => new Circuit([j])).ToList();
        var firstConnections = connections
            .OrderBy(c => c.Len)
            .Take(junctions.Count == 20 ? 10 : 1000);

        var count = 0;
        foreach (var connection in firstConnections)
        {
            var matchingCircuits = circuits.Where(c =>
                c.Contains(connection.A) || c.Contains(connection.B)
            );

            if (!matchingCircuits.Any()) throw new Exception("Unreachable: it's expected to match at least a circuit");

            if (matchingCircuits.Count() > 1)
            {
                circuits.Merge(matchingCircuits);
            }
            count++;
        }

        return circuits
            .Select(c => c.Junctions.Count)
            .OrderByDescending(c => c)
            .Take(3)
            .Aggregate(1, (acc, c) => acc * c)
            .ToString();
    }

    public string SecondSolution()
    {
        return 0.ToString();
    }
}

public record Vec3(int X, int Y, int Z)
{
    public int Distance(Vec3 other)
    {
        return ((X - other.X) * (X - other.X))
            + ((Y - other.Y) * (Y - other.Y))
            + ((Z - other.Z) * (Z - other.Z));
    }
}

public record Junction(Vec3 Position);
public sealed record Connection(Junction A, Junction B, int Len)
{
    public bool Equals(Connection? obj)
    {
        if (obj is null) return false;
        if (Len != obj.Len) return false;
        if (A == obj.A && B == obj.B) return true;
        return B == obj.A && A == obj.B;
    }

    public override int GetHashCode()
    {
        return base.GetHashCode();
    }
}

public record Circuit(HashSet<Junction> Junctions)
{
    public bool Contains(Junction junction) => Junctions.Contains(junction);
    public Circuit Merge(Circuit other) => new([.. Junctions.Union(other.Junctions)]);
}

public static class Day08Extensions
{
    public static void Merge(this List<Circuit> circuits, IEnumerable<Circuit> mergeable)
    {
        if (mergeable.Count() != 2) throw new Exception("Unreachable: invalid count of mergeable");

        var first = mergeable.First();
        var last = mergeable.Last();
        circuits.Remove(first);
        circuits.Remove(last);
        circuits.Add(first.Merge(last));
    }
}