"""Latches whose gate is made of two clocks, that may move together, and that nobody sees from outside: only registers on the edges of the two clocks read them."""

CROSSED = ["en ^ clk", "~(en ^ clk)", "en != clk", "en ? ~clk : clk", "clk ? en : ~en", "en & clk | ~en & ~clk"]   # open on one side of every edge, whatever the other clock is
GATES = ["en ^ clk", "~(en ^ clk)", "en & clk", "en | clk", "en & ~clk", "~en & clk", "en ? clk : g", "clk ? ~en : g", "g & (en ^ clk)", "en", "clk", "~en", "~clk"]
PERIODS = ["clk=4@1,en=2@0", "clk=2@0,en=2@0", "clk=4@0,en=2@0", "clk=2@0,en=6@1", "clk=2@0,en=4@0", "clk=4@0,en=6@1", "clk=6@2,en=4@0"]


def module(name, r):
    plain = r.random() < 0.6; n = 1 if plain else r.randint(1, 3); w = r.choice([1, 1, 4]); wide = f"[{w - 1}:0] " if w > 1 else ""; signals = ["a", "b"]; out = []
    out += [f"module {name}(input clk, input en, input g, input {wide}a, input {wide}b, output logic {wide}q, output logic {wide}s, output logic {wide}t);"]
    for k in range(n):
        x, y = r.choice(signals), r.choice(signals); data = x if plain else r.choice([x, x, f"{x} ^ {y}", f"~{x}", f"en ? {x} : {y}", f"{{{w}{{clk}}}} & {x}"])
        gate = r.choice(CROSSED if plain else GATES[:9] if k == 0 else GATES); start = r.choice(["", f" = {w}'d1", f" = {w}'d0"])
        out += [f"  logic {wide}l{k}{start};", "  " + r.choice([f"always_latch if ({gate}) l{k} = {data};", f"always @* if ({gate}) l{k} = {data};", f"always_latch if ({gate}) l{k} = {data}; else if (en & clk & g) l{k} = {y};"])]; signals.append(f"l{k}")
    if plain:   # one clock reads the latch, the other one only the inputs
        e = r.sample(["clk", "en"], 2); out += [f"  always_ff @({r.choice(['posedge', 'negedge'])} {c}) {r.choice(['', 'if (g) '])}{v} <= {x};" for v, c, x in (("q", e[0], "l0"), ("s", e[1], r.choice("ab")), ("t", e[0], r.choice(["l0", "q", "a ^ l0"])))]
    else:
        for v in "qst"[:r.randint(1, 3)]:
            x, y = r.choice(signals[2:]), r.choice(signals); out.append(f"  always_ff @({r.choice(['posedge', 'negedge'])} {r.choice(['clk', 'en'])}) {r.choice(['', '', 'if (g) '])}{v} <= {x if plain else r.choice([x, x, f'{x} ^ {y}', f'en ? {x} : {y}', f'clk ? {y} : {x}'])};")
    return "\n".join([f"//C {r.choice(PERIODS)}", *out, "endmodule", ""])
