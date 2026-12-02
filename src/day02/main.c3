module app;

import std::io;
import std::time;

fn void main() => @pool()
{
	Clock c = clock::now();
	io::printfn("result: part 1: %d %s", part1(), c.mark());
	io::printfn("result: part 2: %d %s", part2(), c.mark());
}

fn String input() => ((String)file::load_temp("input.txt")!!).trim();

const WAYPOINTS = "roygbv";

fn sz index(char c) => WAYPOINTS.index_of_char(c)!!;

fn long solve1(String prog)
{
	sz sum, pos, next;
	foreach (c : prog)
	{
		next = index(c);
		sum += next - pos;
		if (next <= pos) sum += 6;
		pos = next;
	}
	return (long)sum;
}

fn long solve2(String prog)
{
	sz sum, pos, next;
	sz[<6>] counts;

	foreach (c : prog) counts[index(c)] += 1;

	while (counts.sum() != 0)
	{
		for (sz k = 6; k >= 0; k--)
		{
			next = (pos + k) % 6;
			if (counts[next] > 0)
			{
				sum += k;
				counts[next]--;
				pos = next;
				break;
			}
		}
	}
	return (long)sum;
}

fn long part1() => solve1(input());
fn long part2() => solve2(input());
