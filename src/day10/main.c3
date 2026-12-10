module app;

import std::io;
import std::time;
import std::math;
import std::collections::list;
import std::collections::set;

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
alias Queue = List{State};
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

struct State
{
	Vec[] robots;
	long dist;
}

fn String key(Vec[] robots) => (String)((char*)robots.ptr)[:robots.len * Vec::size];

fn usz idx(usz width, Vec p) => (usz)p.x * width + (usz)p.y;

// distance from every cell to the nearest shelter
fn int[] shelter_distances(Map m)
{
	usz width = m[0].len;
	int[] dist = mem::temp_array(int, (sz)(m.len * width));
	foreach (&d : dist) *d = -1;

	List{Vec} q; q.tinit();
	foreach (int x, row : m)
	{
		foreach (int y, c : row)
		{
			if (c != 'S') continue;
			dist[idx(width, {x, y})] = 0;
			q.push({x, y});
		}
	}
	while (try p = q.pop_first())
	{
		foreach (dir : DIRS4)
		{
			Vec n = p + dir;
			if (try c = m.get(n) && c != '#' && dist[idx(width, n)] < 0)
			{
				dist[idx(width, n)] = dist[idx(width, p)] + 1;
				q.push(n);
			}
		}
	}
	return dist;
}

// robot farthest from a shelter.
fn long estimate(int[] dist, usz width, Vec[] robots)
{
	long h;
	foreach (p : robots) h = math::max(h, (long)dist[idx(width, p)]);
	return h;
}

fn long bfs_distance(Map m, Vec[] start)
{
	usz width = m[0].len;
	int[] dist = shelter_distances(m);
	HashSet{String} done; done.tinit();

	List{Queue} open; open.tinit();
	long first = estimate(dist, width, start);
	while (open.len() <= first) open.push({});
	open.get_ref(first).push({ start, 0 });

	for (long f = first; f < open.len(); f++)
	{
		while (try s = open.get_ref(f).pop())
		{
			if (!done.add(key(s.robots))) continue;
			if (estimate(dist, width, s.robots) == 0) return s.dist;

			foreach (dir : DIRS4)
			{
				Vec[] next = mem::temp_array(Vec, s.robots.len);
				next[..] = s.robots[..];
				foreach (&r : next)
				{
					if (try c = m.get(*r + dir) && c != '#') *r += dir;
				}
				if (done.contains(key(next))) continue;
				long g = s.dist + 1;
				long nf = g + estimate(dist, width, next);
				while (open.len() <= nf) open.push({});
				open.get_ref(nf).push({ next, g });
			}
		}
	}
	return -1;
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
				sum += bfs_distance(map, {{x, y}});
			}
		}
		term *= sum;
	}
	return term;
}

fn long solve2()
{
	long term = 1;
	foreach (map : load_maps())
	{
		List{Vec} robots; robots.tinit();
		foreach (int x, row : map)
		{
			foreach (int y, c : row)
			{
				if (c == '@') robots.push({x, y});
			}
		}
		term *= bfs_distance(map, robots.array_view());
	}
	return term;
}

fn long part1() => solve();
fn long part2() => solve2();
