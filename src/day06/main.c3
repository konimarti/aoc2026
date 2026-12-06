module app;

import std::io;
import std::time;
import std::math;
import std::collections::list;
import std::collections::map;

fn void main() => @pool()
{
	Clock c = clock::now();
	io::printfn("result: part 1: %d %s", part1(), c.mark());
	io::printfn("result: part 2: %s %s", part2(), c.mark());
}

fn String input() => ((String)file::load_temp("input.txt")!!).trim();
fn String[] lines() => input().tsplit("\n", skip_empty: true);

alias Edges = List{int};
alias Grid = HashMap{int, Edges};
alias Memo = HashMap{int, int};
alias Vec = int[<2>];

fn void set_edge(Grid *g, int from_id, int to_id)
{
	if (try to = g.[from_id] && !to.contains(to_id))
	{
		to.push(to_id);
		g.set(from_id, to);
	}
	else
	{
		Edges to; to.tinit();
		to.push(to_id);
		g.set(from_id, to);
	}
}

fn Grid load_grid()
{
	Grid g; g.tinit();
	foreach (line : lines())
	{
		String[] parts = line.tsplit("-", 2, skip_empty: true);
		if (parts.len < 2) continue;
		int from = parts[0].trim().to_int()!!;
		String[] to_nodes = parts[1].trim().tsplit(",", skip_empty: true);
		foreach (name : to_nodes)
		{
			int to = name.trim().to_int()!!;
			set_edge(&g, from, to);
			set_edge(&g, to, from);
		}
	}
	return g;
}

fn Memo bfs_distance(Grid g, Edges q)
{
	Memo dist; dist.tinit();
	foreach (id : q) dist[id] = 0;
	while (try id = q.pop_first())
	{
		foreach (to : g[id]!!)
		{
			if (dist.has_key(to)) continue;
			dist[to] = dist[id]!! + 1;
			q.push(to);
		}
	}
	return dist;
}

fn long solve(Grid g)
{
	Edges q; q.tinit();
	g.@each(; k, edges)
	{
		// collect all outside edges
		if (edges.len() != 4) q.push(k);
	};

	Memo m = bfs_distance(g, q);

	int id, max_dist;
	g.@each(; k, edges)
	{
		int dist = m[k] ?? int::min;
		if (edges.len() == 4 && dist > max_dist)
		{
			max_dist = dist;
			id = k;
		}
	};
	return (long)id;
}

fn Memo distances_from(Grid g, int id)
{
	Edges q; q.tinit();
	q.push(id);
	return bfs_distance(g, q);
}

// The grid laid out in its own frame: corner A is (0,0), corner B is (n,0).
// This frame may be rotated/mirrored relative to the puzzle's.
struct Frame
{
	Memo da;   // hop distance from every node to corner A
	Memo db;   // hop distance from every node to corner B
	int n;     // distance from A to B (side length - 1)
}

// Hop distance = Manhattan distance on a full square grid, so
//   dA = x + y   and   dB = (n - x) + y   =>   x = (dA - dB + n) / 2
fn Vec Frame.at(&self, int id)
{
	int dist_a = self.da[id]!!;
	int dist_b = self.db[id]!!;
	int x = (dist_a - dist_b + self.n) / 2;
	return {x, dist_a - x};
}

// Corners are the nodes with only 2 neighbours. A is any corner;
// B is the corner nearest to A, which sits one side (n) away.
fn Frame build_frame(Grid g)
{
	List{int} corners; corners.tinit();
	g.@each(; k, edges) { if (edges.len() == 2) corners.push(k); };

	Memo da = distances_from(g, corners[0]);
	int b;
	int n = int::max;
	foreach (c : corners.array_view()[1..])
	{
		if (da[c]!! < n) { n = da[c]!!; b = c; }
	}
	return {da, distances_from(g, b), n};
}

fn String solve2(Grid g)
{
	// Where lights 1, 2, 3 must end up in the puzzle's frame.
	Vec[3] want = {{47, 30}, { 29, 59 }, { 56, 35 }};

	// Step 1: lay the grid out in our own frame.
	Frame f = build_frame(g);

	// Step 2: positions relative to light 1, in our frame ...
	Vec u = f.at(2) - f.at(1);       // light 2
	Vec v = f.at(3) - f.at(1);       // light 3
	Vec d = f.at(2026) - f.at(1);    // the light we want

	// ... and for lights 2 and 3 in the puzzle's frame.
	Vec p = want[1] - want[0];
	Vec q = want[2] - want[0];

	// Step 3: find the 2x2 matrix M that maps u -> p and v -> q (this is the
	// unknown rotation/mirroring), by Cramer's rule on M*[u v] = [p q].
	int det = u.x * v.y - v.x * u.y;
	int m00 = (p.x * v.y - q.x * u.y) / det;
	int m01 = (q.x * u.x - p.x * v.x) / det;
	int m10 = (p.y * v.y - q.y * u.y) / det;
	int m11 = (q.y * u.x - p.y * v.x) / det;

	// Step 4: carry light 2026 over, measured from light 1's real position.
	Vec r = {m00 * d.x + m01 * d.y, m10 * d.x + m11 * d.y};
	r += want[0];
	return string::tformat("%d,%d", r.x, r.y);
}

fn long part1() => solve(load_grid());
fn String part2() => solve2(load_grid());
