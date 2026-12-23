"""An initial value that mixes z digits and ones (`reg [3:0] q = 4'bz1z1;`): Verilator treats the register as a tri-state net and ORs the
ones into every later value, circt-verilog reads z as 0. The converter stops. All other uses of z give the same value in both."""
import re

import four_state

OP = re.compile(r"(\s*)(?:(%[\w$.]+) = )?(moore\.[\w.]+)(.*)$")


def check(lines, line_of):
    """lines of `circt-verilog --import-only`; returns the source line of the first register with such a value, or None"""
    start = [i for i, l in enumerate(lines) if re.match(r"\s*moore\.module ", l)] + [len(lines)]
    for a, b in zip(start, start[1:]):
        bad = check_module(lines[a:b])
        if bad: return line_of(bad)
    return None


def check_module(lines):
    ops, inside, block, choice, last = [], False, 0, {}, None   # choice: constants inside a module-level moore.conditional; (place, result, operation, operands and types, line); place 0 is the module itself
    for l in lines:
        if re.match(r"    moore\.procedure ", l): inside, block = "procedure initial" in l, block + 1; continue
        if l.startswith("    }"): inside = False
        m = OP.match(l)
        if m and not inside and len(m.group(1)) > 4 and last and m.group(3) == "moore.constant": choice.setdefault(last, []).append(four_state.parse(m.group(4).strip()))
        if m and len(m.group(1)) == 4: last = m.group(2)
        if m and (inside or len(m.group(1)) == 4): ops.append((block if inside else 0, m.group(2), m.group(3), m.group(4).split(" loc(")[0].strip(), l))
    where = {(place, res): (op, rest) for place, res, op, rest, _ in ops if res}

    def cone(place, name, seen=()):
        """(has z, has a one, is a single constant) for everything the value is made of"""
        op, rest = where.get((place, name)) or where.get((0, name)) or (None, "")
        if op is None or op in ("moore.variable", "moore.net", "moore.read") or name in seen: return False, False, False
        c = four_state.parse(rest) if op == "moore.constant" else None
        if c: return "Z" in c[0], "1" in c[0], True
        inner = [c[0] for c in choice.get(name, []) if c]
        parts = [(any("Z" in c for c in inner), any("1" in c for c in inner))] + [cone(place, x, (*seen, name)) for x in re.findall(r"%[\w$.]+", rest)]
        return any(p[0] for p in parts), any(p[1] for p in parts), False

    for place, _, op, rest, l in ops:
        if op == "moore.variable" or place and (op.endswith("_assign") or op == "moore.yield"):
            for x in re.findall(r"%[\w$.]+", rest):
                z, one, single = cone(place, x)
                if z and (one or not single or op == "moore.yield"): return l
    return None
