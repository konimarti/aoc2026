module app;

import std::io;
import std::time;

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

fn String[] lines() => input().tsplit("\n", skip_empty: true);

alias Vec = int[<2>];
alias Map = String[];

faultdef OUT_OF_BOUNDS;

fn Map grid() => lines();

fn char? Map.get(&self, Vec p)
{
	Vec lo = {0, 0};
	Vec hi = {self.len, self.len};
	if (p.comp_lt(lo).or() || p.comp_ge(hi).or()) return OUT_OF_BOUNDS~;
	return self.[p.x][p.y];
}

fn long is_square(Map *m, Vec p, int side, int rot)
{
	int dx = side - rot;
	int dy = rot;
	Vec[*] corners = { {0, 0}, {dx, dy}, {dx - dy, dy + dx}, { -dy, +dx } };
	foreach (c : corners)
	{
		if (try f = m.get(p + c) && f == '#') continue;
		return 0;
	}
	return 1;
}

fn long solve(bool rotate = false)
{
	Map m = grid();
	int n = m[0].trim().len;
	long squares;
	foreach (int y, row : m)
	{
		for (int x = 0; x < n; x++)
		{
			for (int side = 1; side < n; side++)
			{
				if (!rotate && side > n - x) break;
				for (int rot = 0; rot < (rotate ? side : 1); rot++)
				{
					squares += is_square(&m, {x, y}, side, rot);
				}
			}
		}
	}
	return squares;
}

fn long part1() => solve();
fn long part2() => solve(rotate: true);
