module app;

import std::io;
import std::time;
import std::collections::list;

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

fn long find_repeat(String barcode)
{
	bool found;
	long n = barcode.len;
	char[] rep = mem::temp_array(char, n);

	for (int r = 1; r < n; r++)
	{
		rep[..] = '\0';
		found = true;
		foreach (i, code : barcode)
		{
			if (code == '?') continue;

			sz pos = i % r;

			if (rep[pos] == '\0')
			{
				rep[pos] = code;
			}
			else if (rep[pos] != code)
			{
				found = false;
			}
		}
		if (found) return r;
	}
	return n;
}

fn long solve()
{
	long sum;
	foreach (barcode : lines())
	{
		sum += find_repeat(barcode);
	}
	return sum;
}

fn long solve2()
{
	long sum;
	List{String} code;
	code.tinit();
	foreach (barcode : lines())
	{
		code.push(barcode);
	}
	return find_repeat(string::tjoin(code.array_view(), ""));
}

fn long part1() => solve();
fn long part2() => solve2();
