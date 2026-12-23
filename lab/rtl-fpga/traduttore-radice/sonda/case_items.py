"""`case` with as many constant labels as the selector has values, but some repeated and none equal to 0: circt-verilog 1.165 believes that every
value is covered and drops the default branch (Statements.cpp:594-634: the count stops at once and is still 0, which it reads as "went all the way
round"). With `casez` it does not make that check, and without x, z or ? digits in the labels the two words mean the same."""
import re

import four_state


class Rewrite(Exception):
    """places (line, column) of the `case` words to change in the single text"""


def groups(lines):
    """{(procedure, selector, place of the statement): labels}, only where every label is a comparison made by `case`"""
    out, const, compare, scope = {}, {}, {}, 0
    for l in lines:
        if re.match(r"\s*(?:moore\.module|moore\.procedure|func\.func|moore\.coroutine)\b", l): scope += 1; const, compare = ({} if "procedure" not in l else const), {}
        m = re.match(r"\s*(%[\w.$]+) = moore\.(constant|case_eq|int_to_logic|logic_to_int|to_builtin_int) (.*?)(?: loc\((#loc\d+)\))?$", l)
        if not m: continue
        r, op, rest, lo = m.groups()
        if op == "constant":
            c = four_state.parse(rest)
            if c: const[r] = c[0]
        elif op == "case_eq":
            a, b = re.match(r"(%[\w.$]+), (%[\w.$]+)", rest).groups(); compare[r] = (a, const.get(b))
        else:
            x = re.match(r"%[\w.$]+", rest).group(0)
            if op != "to_builtin_int":
                if x in const: const[r] = const[x]
                if x in compare: compare[r] = compare[x]
            elif x in compare: out.setdefault((scope, compare[x][0], lo), []).append(compare[x][1])
    return out


def believed_complete(labels):
    """the check of circt-verilog, with its mistake"""
    known = sorted((x for x in labels if x is not None), key=lambda x: x.replace("X", "1").replace("Z", "1"))
    if not known or len(known[0]) >= 32 or len(known) != 1 << len(known[0]): return False
    n = 0
    for x in known:
        if x != f"{n:0{len(x)}b}": break
        n += 1
    return n in (0, len(known))


def check(before, after, loc):
    """before: lines as circt-verilog prints them; after: with the constants of Verilator"""
    places, final = set(), groups(after)
    for k, labels in groups(before).items():
        if not believed_complete(labels): continue
        real = final.get(k)
        if real is not None and len({x for x in real if x is not None}) == 1 << len(real[0] or labels[0] or ""): continue
        if real is None or any(x and four_state.has_x(x) for x in real) or k[2] not in loc: raise ValueError(f"line {loc.get(k[2], '?')[0]}")
        places.add(loc[k[2]][:2])
    if places: raise Rewrite(sorted(places))


def rewrite(text, places):
    lines = text.split("\n")
    for row, col in sorted(places, reverse=True):
        head, rest = lines[row - 1][:col - 1], "\n".join([lines[row - 1][col - 1:], *lines[row:]])
        m = re.match(r"(?:\s|\(\*.*?\*\)|unique0?\b|priority\b)*case\b(?![zx])", rest, re.S)
        if not m: raise ValueError(f"line {row}")
        lines[row - 1:] = (head + rest[:m.end()] + "z" + rest[m.end():]).split("\n")
    return "\n".join(lines)
