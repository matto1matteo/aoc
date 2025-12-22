namespace AOC25.Problems;

public class Day07
    : Daily
{
    private readonly string fileName;
    private readonly List<List<Content>> Input = [];

    public Day07(string fileName)
    {
        this.fileName = fileName;
    }

    public string FirstSolution()
    {
        using var reader = new StreamReader(File.OpenRead(fileName));
        var line = reader.ReadLine();
        var count = 0;
        var tachions = new HashSet<int>();
        var start = line!.ToArray()
            .Select((s, i) => (s, i))
            .First(x => x.s == 'S').i;
        tachions.Add(start);
        line = reader.ReadLine();

        while (line is not null)
        {
            var arr = line.ToArray();
            for (int i = 0; i < arr.Length; i++)
            {
                var s = arr[i];
                if (s != '^' || !tachions.Contains(i))
                {
                    continue;
                }
                // var before = tachions.Count;

                tachions.Remove(i);
                tachions.Add(i - 1);
                tachions.Add(i + 1);

                // var after = tachions.Count();
                // if (after > before) count++;
                count++;
            }
            line = reader.ReadLine();
        }
        return count.ToString();
    }

    public string SecondSolution()
    {
        using var reader = new StreamReader(File.OpenRead(fileName));
        var line = reader.ReadLine();
        var start = line!.ToArray()
            .Select((s, i) => (s, i))
            .First(x => x.s == 'S').i;
        Input.Add(
            [..line!
                .Select<char, Content>(x => 
                {
                    return x switch
                    {
                        'S' => new Source(),
                        '.' => new Empty(),
                        '^' => new Splitter(),
                        _ => throw new Exception("Unreachable")
                    };
                })]
        );

        line = reader.ReadLine();

        while (line is not null)
        {
            Input.Add(
                [.. line
                    .Select<char, Content>(x => 
                    {
                        return x switch
                        {
                            'S' => new Source(),
                            '.' => new Empty(),
                            '^' => new Splitter(),
                            _ => throw new Exception("Unreachable")
                        };
                    })]
            );
            line = reader.ReadLine();
        }

        var startPosition = new Position(start, 0);
        return FindSolution(startPosition).ToString();
    }

    private long FindSolution(Position start)
    {
        var map = PopulateMap(start, new Dictionary<Position, long>());
        return map[start];
    }

    private IDictionary<Position, long> PopulateMap(Position tachion, IDictionary<Position, long> map)
    {
        if (map.TryGetValue(tachion, out var value)) {
            return map;
        }
        var x = tachion.X;
        var y = tachion.Y;

        // Take the next splitter
        var nextSplitter = Input
            .Select((r, j) => (r, j))
            .Where(r => r.j > y)
            .Where(r =>
                r.r
                    .Select((c, i) => (c, i))
                    .Any(c => c.c is Splitter && c.i == x)
            );
        
        // If no splitter is found, it means that we would reach the exit
        // without splitting the timeline, so we add one
        if (!nextSplitter.Any())
        {
            map[tachion] = 1;
            return map;
        }

        var nextRow = nextSplitter.First();
        var next = nextRow.r[x];
        map = PopulateMap(new(x - 1, nextRow.j), map);
        map = PopulateMap(new(x + 1, nextRow.j), map);
        map[tachion] = map[new(x - 1, nextRow.j)] + map[new(x + 1, nextRow.j)];
        return map;
    }

    record Content(char V);
    record Source() : Content('S');
    record Empty() : Content('.');
    record Splitter() : Content('^');
    record Beam(): Content('|');
}

public record Position(int X, int Y);