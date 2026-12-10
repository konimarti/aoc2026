module app;

import std::io;
import std::time;
import std::collections::list;
import std::collections::map;

fn void main() => @pool()
{
	Clock c = clock::now();
	io::printfn("result: part 1: %d %s", part1(), c.mark());
	io::printfn("result: part 2: %d %s", part2(), c.mark());
}

fn String input()
{
	$if $feat(EXAMPLE):
		return ((String)file::load_temp("example.txt")!!).trim();
	$else
		return ((String)file::load_temp("input.txt")!!).trim();
	$endif
}

fn String[] lines() => input().tsplit("\n", skip_empty: false);

alias Vec = int[<2>];
alias Queue = List{Vec};
alias Map = String[];
alias Maps = List{Map};

const Vec[*] DIRS4 = { {0, -1}, { 0, 1 }, { -1, 0 }, { 1, 0 } };

faultdef OUT_OF_BOUNDS;

fn char? Map.get(&self, Vec p)
{
	Vec lo = {0, 0};
	Vec hi = {self.len, self.len > 0 ? self.[0].len : 0};
	if (p.comp_lt(lo).or() || p.comp_ge(hi).or()) return OUT_OF_BOUNDS~;
	return self.[p.x][p.y];
}

fn usz idx(usz width, Vec p) => (usz)p.x * width + (usz)p.y;

fn long bfs_distance(Map m, Vec start)
{
	usz width = m.len > 0 ? m.[0].len : 0;
	sz cells = (sz)(m.len * width);
	bool[] seen = mem::temp_array(bool, cells);
	long[] dist = mem::temp_array(long, cells);
	foreach (&d : dist) *d = -1;

	Queue q; q.tinit();
	seen[idx(width, start)] = true;
	dist[idx(width, start)] = 0;
	q.push(start);

	while (try p = q.pop_first())
	{
		long d = dist[idx(width, p)];
		foreach (dir : DIRS4)
		{
			Vec n = p + dir;
			if (try c = m.get(n) && c != '#' && !seen[idx(width, n)])
			{
				seen[idx(width, n)] = true;
				dist[idx(width, n)] = d + 1;
				if (c == 'S') return d + 1;
				q.push(n);
			}
		}
	}
	unreachable();
}

fn Maps load_maps()
{
	Maps maps; maps.tinit();
	String text = input().treplace("\r\n", "\n");
	foreach (block : text.tsplit("\n\n"))
	{
		maps.push(block.tsplit("\n"));
	}
	return maps;
}

fn long solve()
{
	long term = 1;
	foreach (map : load_maps())
	{
		long sum;
		foreach (int x, row : map)
		{
			foreach (int y, c : row)
			{
				if (c != '@') continue;
				sum += bfs_distance(map, {x, y});
			}
		}
		term *= sum;
	}
	return term;
}

fn long part1() => solve();
fn long part2() => 0;
