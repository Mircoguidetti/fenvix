"""Random circuits where any of the inputs may be given as a clock, also those that no process follows: each goes, through a chain of wires, latches, registers, functions and elements of arrays, to an end that may be anything that reads a signal: an output, the data, the edge, the `iff` or the reset of a process, what opens a latch, an address. The translator has to know by itself which of them it may take as ordinary inputs."""


def module(name, r):
    names = ["ca", "cb", "cc", "cd"]; given = sorted(r.sample(names, r.choice([1, 1, 2, 2, 3]))); clocks = [f"{n}={p}@{r.randrange(p // 2)}" for n in given for p in [r.choice([2, 2, 4, 4, 6, 10])]]
    lines, made, k = [f"//C {','.join(clocks)}", f"module {name}(input {', '.join(names)}, input f, input [7:0] a, output logic [7:0] o, p, output logic q, output [7:0] y);"], [], 0
    some = lambda: r.choice([*names, *names, *made, *made])   # noqa: E731
    ends = [n for n in names if r.random() < .8] or names[:1]
    for n in ends:
        x = n
        for _ in range(r.choice([0, 1, 1, 2, 2, 3])):
            k += 1; v = f"s{k}"; other = some(); first = r.choice(["", "", " = 1"])
            gate = r.choice([(other, "!"), (f"~{other}", "")])   # a clock gate: what the latch lets through is seen only when it is closed, so nothing of it is left in the signal that comes out
            lines += [r.choice([
                *[f"logic k{k}{first}; always_latch if ({gate[1]}{other}) k{k} = {r.choice([x, x, f'{x} | f', f'{x} & {some()}', f'~{x}'])}; wire {v} = {gate[0]} & {r.choice(['', '~'])}k{k};"] * 4,
                f"logic k{k}{first}; always_latch if ({gate[1]}{other}) k{k} = {x}; wire {v} = {gate[0]} ? k{k} : f;", f"logic k{k}{first}; always_latch if ({gate[1]}{other}) k{k} = {x}; wire {v} = ~{gate[0]} | k{k};",
                f"logic k{k}[2]; always_latch if ({gate[1]}{other}) begin k{k}[0] = f; k{k}[1] = {x}; end wire {v} = {gate[0]} & k{k}[1];",
                f"function automatic logic g{k}(input logic z); return z & {x}; endfunction logic k{k}; always_latch if ({gate[1]}{other}) k{k} = g{k}({r.choice(['f', '1', some()])}); wire {v} = {gate[0]} & k{k};",
                f"wire {v} = {r.choice(['', '~'])}{x};", f"wire {v} = {x} {r.choice('&|^')} {other};", f"wire {v} = f ? {x} : {other};",
                f"logic {v}{first}; always_latch if ({r.choice(['', '!'])}{other}) {v} = {x};", f"logic {v}{first}; always_latch if ({r.choice(['', '!'])}{other}) {v} = {x} {r.choice('&|^')} f;", f"logic {v}{first}; always_latch if ({r.choice(['', '!'])}{x}) {v} = {r.choice(['f', 'a[0]', other])};",
                f"logic {v}{first}; always_ff @({r.choice(['posedge', 'negedge'])} {other}) {v} <= {x};", f"logic {v}{first}; always_ff @({r.choice(['posedge', 'negedge'])} {x}) {v} <= {r.choice([f'~{v}', 'f', 'a[1]', other])};",
                f"function automatic logic g{k}(input logic z); return z & {x}; endfunction wire {v} = g{k}({other});",
                f"logic [3:0] m{k}; always_latch if ({r.choice(['', '!'])}{other}) m{k}[a[1:0]] = {x}; wire {v} = m{k}[{r.choice(['1', 'a[2:1]'])}];",
                f"struct packed {{logic x, y;}} t{k}; always_latch if ({r.choice(['', '!'])}{other}) t{k} = {{{x}, ~{x}}}; wire {v} = t{k}.{r.choice('xy')} & {some()};"])]
            made.append(v); x = v
    edge = lambda: r.choice(["posedge", "negedge"])   # noqa: E731
    at, other = some(), some()
    lines.append(r.choice([f"always_ff @({edge()} {at}) o <= o + 1;", f"always_ff @({edge()} {at} iff {other}) o <= a;", f"always_ff @({edge()} {at} or posedge {other}) if ({other}) o <= 0; else o <= o + a;", f"always_ff @({edge()} {at}) o <= a; always_comb begin end"]))
    at, other = some(), some()
    lines.append(r.choice([f"always_ff @({edge()} {at}) if ({other}) p <= p + 1;", f"always_latch if ({at}) p = a ^ {{8{{{other}}}}};", f"logic [7:0] m [4]; always_ff @({edge()} {at}) m[{{f, {other}}}] <= a; assign p = m[a[1:0]];", f"assign p = {{8{{{at}}}}};", "assign p = 0;"]))
    lines.append(r.choice([f"assign q = {some()};", f"always_ff @({edge()} {some()}) q <= {some()};", "assign q = f;", "assign q = f;"]))
    return "\n".join([*lines, f"assign y = {r.choice(['o', 'a', f'a + {some()}'])};", "endmodule"]) + "\n"
