module app;

import std::io;
import std::time;
import std::math;
import std::collections::list;
import std::collections::map;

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

faultdef NOT_FOUND;

enum InstructionKind
{
	AT,   // coordinates
	FROM, // displacement
	BETWEEN,
}

struct Instruction (Printable)
{
	InstructionKind kind;
	Vec vec;
	String[2] from_to;
}

fn sz? Instruction.to_format(&self, Formatter *f) @dynamic
{
	return f.printf("%s %s %s", self.kind, self.vec, self.from_to);
}

struct Line
{
	String name;
	Instruction instr;
}


alias Lines = List{Line};
// a name can have several instructions
alias Instructions = HashMap{String, List{Instruction}};
alias Visited = HashMap{String, bool};
alias Vec = long[<2>];
alias Matrix = Slice2d{long};

fn Lines load()
{
	Lines all; all.tinit();
	foreach (line : lines())
	{
		String[] p = line.trim().tsplit(" ");
		if (p.len < 4) continue;
		String h = p[0].trim();
		switch
		{
			case p[2] == "at":
				String[] pos = p[3].trim().tsplit(",");
				if (pos.len != 2) unreachable("invalid coords");
				all.push({ h, { AT, { pos[0].to_int()!!, pos[1].to_int()!! }, {} } });
			case p[2] == "between":
				String left = p[3].trim();
				String right = p[5].trim();
				all.push({ h, { BETWEEN, {}, {left, right} } });
			case p[3] == "from":
				String[] pos = p[2].trim().tsplit(",");
				if (pos.len != 2) unreachable("invalid coords");
				all.push({ h, { FROM, { pos[0].to_int()!!, pos[1].to_int()!! }, {p[4].trim(), ""} } });
		}
	}
	return all;
}

// try every instruction for s until one resolves
fn Vec? locate(Instructions *instr, Visited *visited, String s)
{
	if (visited.has_key(s)) return NOT_FOUND~;
	visited.set(s, true);
	defer visited.remove(s);

	if (try list = instr.get(s))
	{
		foreach (in : list)
		{
			switch (in.kind)
			{
				case AT:
					return in.vec;
				case FROM:
					if (try start = locate(instr, visited, in.from_to[0]))
					{
						return in.vec + start;
					}
				case BETWEEN:
					if (try from = locate(instr, visited, in.from_to[0]))
					{
						if (try to = locate(instr, visited, in.from_to[1]))
						{
							return from + (to - from) / 2;
						}
					}
			}
		}
	}
	return NOT_FOUND~;
}

fn String solve(Lines all, String s)
{
	Instructions instr; instr.tinit();
	foreach (line : all)
	{
		List{Instruction} list = instr.get(line.name) ?? {};
		if (!list.len()) list.tinit();
		list.push(line.instr);
		instr[line.name] = list;
	}
	Visited visited; visited.tinit();
	Vec found = locate(&instr, &visited, s)!!;
	return string::tformat("%d,%d", found[0], found[1]);
}

fn int col(HashMap{String, int} *ids, String s)
{
	if (try c = ids.[s]) return c;
	return -1;
}

fn void set_col(HashMap{String, int} *ids, String s)
{
	if (col(ids, s) < 0) ids.[s] = (int)ids.len();
}

fn void swap_rows(Matrix a, Vec[] b, int r1, int r2)
{
	long[] row1 = a[r1];
	long[] row2 = a[r2];
	foreach (i, &x : row1) @swap(*x, row2[i]);
	@swap(b[r1], b[r2]);
}

// row_i = p * row_i - f * row_h, then divide by the gcd to keep the numbers small
fn void eliminate(Matrix a, Vec[] b, int h, int i, int k)
{
	long[] top = a[h];
	long[] row = a[i];
	long p = top[k];
	long f = row[k];
	foreach (j, &col : row) *col = p * (*col) - f * top[j];
	b[i] = b[i] * p - b[h] * f;

	// Use gcd to avoid overlfow
	long g = math::gcd(b[i][0], b[i][1]);
	foreach (col : row) g = math::gcd(g, col);
	g = math::abs(g);
	if (g <= 1) return;
	foreach (&col : row) *col /= g;
	b[i] /= g;
}

fn String solve2(Lines all, String s)
{
	// Collect all variables (even those not with an input line).
	HashMap{String, int} ids; ids.tinit();
	foreach (line : all)
	{
		set_col(&ids, line.name);
		if (line.instr.from_to[0].len) set_col(&ids, line.instr.from_to[0]);
		if (line.instr.from_to[1].len) set_col(&ids, line.instr.from_to[1]);
	}

	// build matrix of linear equations
	int m = (int)all.len();
	int n = (int)ids.len();
	io::printfn("%d equations, %d unknowns", m, n);

	long[] buf = mem::temp_array(long, (sz)m * n);
	Matrix a = { &buf[0], n, 0, m, 0, n };
	Vec[] b = mem::temp_array(Vec, m);
	foreach (r, line : all)
	{
		Instruction v = line.instr;
		int me = col(&ids, line.name);
		long[] row = a[r];
		switch (v.kind)
		{
			case AT:
				// A = vec
				row[me] = 1;
				b[r] = v.vec;
			case BETWEEN:
				// A between B and C
				// A = B + (C-B)/2
				// 2A = 2B + C - B
				// 2A - B - C = 0
				row[me] += 2;
				row[col(&ids, v.from_to[0])] -= 1;
				row[col(&ids, v.from_to[1])] -= 1;
			case FROM:
				// A = B + vec
				// A - B = vec
				row[me] += 1;
				row[col(&ids, v.from_to[0])] -= 1;
				b[r] = v.vec;
		}
	}

	// run wikipedia's gauss elimination
	int[] pivot = mem::temp_array(int, n);
	pivot[..] = -1;
	int h = 0;
	int k = 0;
	while (h < m && k < n)
	{
		// find a row at or below h in col k
		int i_max = -1;
		for (int i = h; i < m; i++)
		{
			if (a[i][k] != 0)
			{
				i_max = i;
				break;
			}
		}
		if (i_max < 0)
		{
			k++;
			continue;
		}
		swap_rows(a, b, h, i_max);
		for (int i = 0; i < m; i++)
		{
			if (i != h && a[i][k] != 0) eliminate(a, b, h, i, k);
		}
		pivot[k] = h;
		h++;
		k++;
	}
	io::printfn("rank: %d", h);

	int k_name = col(&ids, s);
	int r = pivot[k_name];
	Vec found = b[r] / a[r][k_name];
	return string::tformat("%d,%d", found[0], found[1]);
}

fn String part1() => solve(load(), "SHOVEL");
fn String part2() => solve2(load(), "X");
