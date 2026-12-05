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

fn String[] lines() => input().tsplit("\n", skip_empty: true);

struct State
{
	int num;
	int n;
}
fn void State.press(&self, String button)
{
	self.n++;
	if (button == "oct")
	{
		String octal = string::tformat("%o", self.num);
		self.num = octal.to_int()!!;
	}
	else if (button == "bksp")
	{
		self.num /= 10;
	}
	else if (button.starts_with("*"))
	{
		self.num *= button[1..].to_int()!!;
	}
	else if (button.starts_with("/"))
	{
		self.num /= button[1..].to_int()!!;
	}
	else if (button.contains("->"))
	{
		String[] nums = button.tsplit("->");
		String rep = string::tformat("%s", self.num);
		self.num = rep.treplace(nums[0], nums[1]).to_int()!!;
	}
	else
	{
		self.num *= 10;
		self.num += button.to_int()!!;
	}
}

fn long solve(bool part2 = false)
{
	long sum;
	String[] buttons = lines()[0].tsplit(" ");
	foreach (&button : buttons) *button = button.trim("[]");

	HashMap{int, int} collector;
	collector.tinit();

	HashMap{int, bool} seen;
	seen.tinit();

	List{State} q;
	q.tinit();
	q.push({0, 0});
	while (try s = q.pop())
	{
		collector[s.num]++;
		if (!part2 && s.n >= 3) continue;
		foreach (i, button : buttons)
		{
			State next = s;
			next.press(button);
			if (part2)
			{
				if (next.num > 9999) continue;
				if (try found = seen[next.num] && found) continue;
			}
			q.push(next);
			seen[next.num] = true;
		}
	}

	collector.@each(; int k, int v) { if (v > 0) sum += k; };
	return sum;
}

fn long part1() => solve();
fn long part2() => solve(part2: true);
