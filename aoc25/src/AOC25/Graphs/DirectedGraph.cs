using System.Collections;
using System.Diagnostics;

namespace AOC25.Graphs;

[Serializable]
public class NodeNotFoundException : Exception
{
    public NodeNotFoundException() { }
    public NodeNotFoundException(string message) : base(message) { }
    public NodeNotFoundException(string message, Exception inner) : base(message, inner) { }
}

public record Node<T>(T Data);
public record DirectedEdge<T>(Node<T> S, Node<T> D);
public class DirectedGraph<T>
{
    public HashSet<DirectedEdge<T>> Edges { get; set; } = new();
    public HashSet<Node<T>> Nodes {
        get => Edges.SelectMany(e => new Node<T>[]{e.S, e.D}).ToHashSet();
    }
    public List<Node<T>> Wells
    {
        get => Nodes.Where(n => IsWell(n.Data)).ToList();
    }

    public DirectedGraph()
    {
        
    }

    public DirectedGraph(params DirectedEdge<T>[] edges)
    {
        foreach (var edge in edges)
        {
            Edges.Add(edge);
        }
    }

    public Node<T> Node(T value) => Nodes.FirstOrDefault(n => n.Data!.Equals(value)) ?? throw new NodeNotFoundException($"Node {value} not found");
    public bool IsNode(T value) => Edges.Any(e => e.S.Data!.Equals(value) || e.D.Data!.Equals(value));
    public bool IsWell(T value) => !Edges.Any(e => e.S.Data!.Equals(value));
    public bool IsWell(Node<T> value) => !Edges.Any(e => e.S.Equals(value));

    public CountPathResult CountPathToNode(Node<T> source, Node<T> dest, IDictionary<Node<T>, IDictionary<Node<T>, long>> map )
    {
        // value already calculated
        if (map.TryGetValue(dest, out var value) && value.TryGetValue(source, out var total))
        {
            return new(total, map);
        }
        // Base case: source == dest, 0
        if (source.Equals(dest))
        {
            map.Add(dest, new Dictionary<Node<T>, long>());
            map[dest].Add(source, 0);
            return new(Paths: 0, Map: map);
        }

        // compute the sum of all the possibile paths from v to dest
        // for every v in Edge(source, v)
        long sum = 0;
        foreach (var (_, d) in Edges.Where(e => e.S == source && e.D != dest))
        {
            if (!map.TryGetValue(dest, out value))
            {
                map.Add(dest, new Dictionary<Node<T>, long>());
                value = map[dest];
            }
            if (value?.ContainsKey(source) == false)
            {
                (_, map) = CountPathToNode(d, dest, map);
            }

            sum += map[dest][d];
        }

        var result = Edges.Contains(new(source, dest))
            ? 1 + sum
            : sum;
        
        map[dest][source] = result;
        
        return new(result, map);
    }

    public int Size(T data)
    {
        if (!IsNode(data)) throw new Exception("Node does not belong to graph");

        return Edges.Count(e => e.S.Data!.Equals(data));
    }

    public int Size(Node<T> node)
    {
        return Size(node.Data);
    }

    public record CountPathResult(long Paths, IDictionary<Node<T>, IDictionary<Node<T>, long>> Map);
}
