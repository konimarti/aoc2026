module app;

import std::io;
import std::time;
import std::collections;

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

struct KeyValue
{
	String k;
	long v;
}
fn bool KeyValue.less(&self, KeyValue o) => self.v < o.v;

fn long solve() <Type>
{
	HashMap{String, int} m;
	m.tinit();
	foreach (id : lines()) m[id] += 1;

	Type q;
	q.tinit();
	m.@each(; String k, long v) { q.push({k, v}); };

	long result = 1;
	for (int i = 0; i < 3; i++) result *= q.pop()!!.k.to_long()!!;
	return result;
}

alias PQueueMax = PriorityQueueMax{KeyValue};
fn long part1() => solve{PQueueMax}();

alias PQueueMin = PriorityQueue{KeyValue};
fn long part2() => solve{PQueueMin}();
