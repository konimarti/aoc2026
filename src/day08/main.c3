module app;

import std::io;
import std::time;
import std::collections::list;

fn void main() => @pool()
{
	Clock c = clock::now();
	io::printfn("result: part 1: %s %s", part1(), c.mark());
	io::printfn("result: part 2: %s %s", part2(), c.mark());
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


struct Password
{
	String seed;
	long start;
	long len;
}

fn Password load_password(bool part2 = false)
{
	String[] data = lines();
	if (data.len < 3) unreachable();
	return {
		.seed  = data[0][6..].trim(),
		.start = (part2 ? 100000000000000 : 0) + data[1][15..].to_int()!!,
		.len   = data[2][16..].to_int()!!,
	};
}

// follow back the position pos until we reach the seed
fn char char_at(String seed, long pos)
{
	while (pos >= seed.len)
	{
		// find number of steps to get to pos
		long n = 1;
		long step_start = seed.len;
		while (pos >= step_start + n)
		{
			step_start += n;
			n++;
		}

		// step n starting pos is at n-1 and from there, we copy n
		// letters, so add an additional n-1 steps to get the end pos
		// of the step, minus the k offset backwards
		long k = pos - step_start;
		pos = (n - 1) + (n - 1) - k;
	}
	return seed[pos];
}

fn String solve(Password p)
{
	List{char} pass; pass.tinit();
	for (int i = 0; i < p.len; i++)
	{
		// n-th letter is at pos n-1
		long pos = p.start + (long)i - 1;
		pass.push(char_at(p.seed, pos));
	}
	return (String)pass.array_view();
}

fn String part1() => solve(load_password());
fn String part2() => solve(load_password(part2: true));
