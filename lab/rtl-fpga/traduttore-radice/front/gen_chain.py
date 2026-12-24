"""Random circuits made of random circuits: from two to four modules of the other generators, one after the other. The outputs of the first ones go into the data, the
resets and sometimes the clocks of the next ones, so that every form meets the others across the border of a module."""
import re

WIDTHS = {"byte": 8, "shortint": 16, "int": 32, "integer": 32, "longint": 64}


def ports(text, name):
    """[(direction, width, port)] of a module written by the other generators; None as width for an array"""
    head = re.search(rf"^\s*module\s+{name}\s*\((.*?)\)\s*;", text, re.M | re.S).group(1); out = []
    for x in re.split(r",(?![^\[{(]*[\]})])", head):
        m = re.fullmatch(r"\s*(input|output)\s+(?:reg\s+|logic\s+|wire\s+|bit\s+)?(int\s+|integer\s+|byte\s+|shortint\s+|longint\s+)?(?:signed\s+|unsigned\s+)?(?:\[(\d+):(\d+)\])?\s*(\w+)\s*(\[.*\])?\s*", x)
        if not m: raise ValueError(f"port not understood: {x}")
        width = WIDTHS[m.group(2).strip()] if m.group(2) else abs(int(m.group(3) or 0) - int(m.group(4) or 0)) + 1; out.append((m.group(1), None if m.group(6) else width, m.group(5)))
    return out


def module(name, r, write):
    """write(name, r): the text of a module of another generator"""
    texts, parts = [], []
    for k in range(r.randint(2, 4)):
        if parts and r.random() < .25: parts.append(r.choice(parts)); continue   # the same module twice
        t = write(f"{name}_u{k}", r); found = ports(t, f"{name}_u{k}")
        if r.random() < .3: t = re.sub(rf"(^\s*module\s+{name}_u{k}\s*\(.*?\)\s*;)", r"\1 // verilator no_inline_module" + "\n", t, count=1, flags=re.M | re.S)
        texts.append(t); parts.append((f"{name}_u{k}", found))
    body, outs, clocks, resets = [], [], ["clk", "clk2"], ["rst_n"]
    if r.random() < .5: body.append("  reg half = 0; always @(posedge clk) half <= ~half;"); clocks.append("half")
    if r.random() < .4: body.append("  reg open; always @* if (!clk) open = en; wire gate = clk & open;"); clocks.append("gate")
    if r.random() < .4: body.append(f"  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = {r.choice(['clk & open2', 'clk | ~open2'])};"); clocks.append("gate2")
    if r.random() < .3: clocks.append("~clk")
    if r.random() < .5: body.append("  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};"); resets.append("late[1]")
    bits, total = "{d, e}", 24   # what the data of the next module are taken from
    for k, (kind, found) in enumerate(parts):
        wires, mine, near = [], 0, r.choice(clocks)
        for direction, w, port in found:
            if w is None: wires.append(f".{port}()"); continue
            if direction == "output": body.append(f"  wire [{w - 1}:0] w{k}_{port};"); wires.append(f".{port}(w{k}_{port})"); mine += w; continue
            if re.fullmatch(r"clk\w*", port): x = r.choice(clocks) if port != "clk" or r.random() < .4 else r.choice([near, "clk"])
            elif re.fullmatch(r"rst\w*", port): x = r.choice(resets if r.random() < .8 else [f"bus{k}[{r.randrange(total)}]"]); x = x if port.endswith("_n") else f"~{x}"
            else:
                w0 = min(w, total); low = r.randrange(total - w0 + 1); x = f"bus{k}[{low + w0 - 1}:{low}]"
                if r.random() < .3 and w <= 24: x = f"{x} ^ {{d, e}}"
            wires.append(f".{port}({x})")
        body.insert(len(body) - sum(1 for d, w, _ in found if d == "output" and w), f"  wire [{total - 1}:0] bus{k} = {bits};"); body.append(f"  {kind} u{k}({', '.join(wires)});")
        names = [f"w{k}_{p}" for d, w, p in found if d == "output" and w]; outs += names; total += mine; bits = "{" + ", ".join(names + [f"bus{k}"]) + "}"
        if mine and r.random() < .3: body.append(f"  wire some{k} = w{k}_{names and names[0].split('_', 1)[1]}[0];"); clocks.append(f"some{k}")
    head = f"module {name}(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [{total - 1}:0] o);"
    return "\n".join([*texts, head, *body, f"  assign o = {bits};", "endmodule", ""])
