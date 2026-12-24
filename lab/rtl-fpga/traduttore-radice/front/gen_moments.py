"""Every way of writing a signal, in front of every way of reading it. The mistakes that were left after 80.000 random circuits were all of one kind: which value a process
sees in the middle of a tick, while others are still running. Here nothing is left to chance: a circuit is a writer, a path and a reader (with its clock and = or <=), and the
seeds from N to N + len(ALL) - 1 give all the combinations, whatever N is; the rest (functions, order of the text) comes from the seed."""

NEXT = ["en", "~s", "s ^ en", "d[0] & sel", "sel"]            # what the writer gives to its bit s, and to its word w
WORD = ["d", "w + d", "w ^ e", "{w[2:0], en}", "e"]
FRESH, FRESH_WORD = ["en", "d[0] ^ sel", "sel"], ["d", "d + e", "d ^ e"]   # the same without the old value


def on(event, how, r, more=""): return f"always @({event}) {more}begin s {how} {r.choice(NEXT)}; w {how} {r.choice(WORD)}; end"


def divider(name, how): return f"reg {name} = 0; always @(posedge clk) {name} {how} ~{name};"


def reset(clock, signal, how, r): return on(f"{clock} or negedge {signal}", how, r, f"if (!{signal}) begin s {how} {r.choice('01')}; w {how} {r.randrange(16)}; end else ")


REG = "reg s = 0; reg [3:0] w = 0;"
WRITERS = {
    "input": lambda r: "wire s = en; wire [3:0] w = d;",
    "late": lambda r: f"{REG} {on('posedge clk', '<=', r)}",
    "now": lambda r: f"{REG} {on('posedge clk', '=', r)}",
    "fall": lambda r: f"{REG} {on('negedge clk', r.choice(['=', '<=']), r)}",
    "other": lambda r: f"{REG} {on('posedge clk2', r.choice(['=', '<=']), r)}",
    "after": lambda r: f"{REG} {divider('div', '<=')} {on('posedge div', '<=', r)}",
    "after_now": lambda r: f"{REG} {divider('div', '=')} {on('posedge div', '<=', r)}",
    "now_after": lambda r: f"{REG} {divider('div', '<=')} {on('posedge div', '=', r)}",
    "now_after_now": lambda r: f"{REG} {divider('div', '=')} {on('posedge div', '=', r)}",
    "reset": lambda r: f"{REG} {reset('posedge clk', 'rst_n', r.choice(['=', '<=']), r)}",
    "reset_inside": lambda r: f"{REG} reg r1 = 0; always @(posedge clk) r1 <= rst_n; {reset('posedge clk', 'r1', r.choice(['=', '<=']), r)}",
    "reset_now": lambda r: f"{REG} reg r1 = 0; always @(posedge clk) r1 = rst_n; {reset(r.choice(['posedge', 'negedge']) + ' clk', 'r1', '<=', r)}",
    "latch_low": lambda r: f"reg s; reg [3:0] w; always_latch if (!clk) begin s = {r.choice(FRESH)}; w = {r.choice(FRESH_WORD)}; end",
    "latch_high": lambda r: f"reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (clk) begin s = c[0] ^ en; w = c; end",
    "latch_input": lambda r: f"reg s; reg [3:0] w; always_latch if (sel) begin s = {r.choice(FRESH)}; w = {r.choice(FRESH_WORD)}; end",
    "memory": lambda r: f"reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] {r.choice(['=', '<='])} {{en, e}}; wire s; wire [3:0] w; assign {{s, w}} = m[e[1:0]];",
    "two": lambda r: "reg s = 0; reg [3:0] w = 0; " + " ".join(f"always @(posedge clk) if ({c}) begin s {h} {r.choice(NEXT)}; w {h} {r.choice(WORD)}; end" for h in (r.choice(["=", "<="]),) for c in ("en", "sel")),
    "list": lambda r: "reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always @(c) begin s = c[1] ^ en; w = c ^ e; end",
}
PATHS = {   # from s and w to t and x
    "none": lambda r: "",
    "wire": lambda r: f"wire t = s {r.choice('^&|')} {r.choice(['en', 'sel', 'd[1]'])}; wire [3:0] x = w {r.choice('+^&')} e;",
    "star": lambda r: "reg t; reg [3:0] x; always @* begin t = s; x = w; if (en) begin t = ~t; x = x + 1; end end",
    "vector": lambda r: "wire [3:0] k; " + " ".join(r.sample(["assign k[0] = s;", "assign k[1] = k[0] ^ d[1];", f"assign k[2] = k[1] {r.choice('&|^')} sel;", "assign k[3] = k[2] ^ w[0];"], 4)) + " wire t = k[2]; wire [3:0] x = k;",
    "loop": lambda r: "wire a, b; " + " ".join(r.sample(["assign a = sel & b;", "assign b = s | a;"], 2)) + " wire t = b; wire [3:0] x = {w[3:1], a};",
    "module": lambda r: "wire t; wire [3:0] x; Path u0(s, w, sel, t, x);",
}
CLOCKS = {
    "clk": "posedge clk", "fall": "negedge clk", "clk2": "posedge clk2", "inside": "posedge dv", "inside_now": "posedge dw",
}
OWN = {"inside": divider("dv", "<="), "inside_now": divider("dw", "=")}
MEMORY = "reg [3:0] mm [0:3];"


def readers(t, x):
    """{name: (it has a clock of its own, text)}; C is the event of the clock, <- is = or <="""
    return {
        "clock": (False, f"always @(posedge {t}) y <- y + d;"),
        "clock_fall": (False, f"always @(negedge {t}) y <- {x};"),
        "changes": (False, f"always @({x}) y <- {x} + y;"),
        "data": (True, f"always @(C) if ({t}) y <- {x} + y;"),
        "iff": (True, f"always @(C iff {t}) y <- y + d;"),
        "iff_data": (True, f"always @(C iff {t}) y <- {x};"),
        "reset": (True, f"always @(C or posedge {t}) if ({t}) y <- 5; else y <- y + d;"),
        "reset_load": (True, f"always @(C or negedge {t}) if (!{t}) y <- {x}; else y <- y ^ d;"),
        "sampled": (True, f"always @(C) begin y <- $sampled({x}); z <- $sampled({t}); end"),
        "past": (True, f"always @(C) begin y <- $past({x}); z <- $rose({t}); end"),
        "past_reset": (True, f"always @(C or negedge rst_n) if (!rst_n) y <- 0; else if ($fell({t}) | $changed({x})) y <- y + 1;"),
        "gate": (False, f"reg g; always_latch if (!clk) g = {t}; wire gc = clk & g; always @(posedge gc) y <- {x};"),
        "gate_plain": (False, f"wire gc = clk & {t}; always @(posedge gc) y <- y + d;"),
        "latch_enable": (False, f"always_latch if ({t}) y = d;"),
        "latch_clock": (False, f"always_latch if (clk & {t}) y = {x};"),
        "latch_data": (False, f"always_latch if (!clk) y = {x};"),
        "memory_write": (True, f"{MEMORY} always @(C) if ({t}) mm[{x}[1:0]] <- {x} ^ d; assign y = mm[e[1:0]];"),
        "memory_read": (True, f"{MEMORY} always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(C) y <- mm[{x}[1:0]];"),
    }


ALL = [(w, p, q, c, how) for w in WRITERS for p in PATHS for q, (own, text) in readers("t", "x").items() for c in (CLOCKS if own else ["clk"]) for how in (("<=", "=") if "<-" in text else ("=",))]


def module(name, r, seed):
    writer, path, reader, clock, how = ALL[seed % len(ALL)]
    _, text = readers(*(("s", "w") if path == "none" else ("t", "x")))[reader]; text = text.replace("<-", how).replace("(C", f"({CLOCKS[clock]}")
    parts = [f"  {WRITERS[writer](r)}", f"  {PATHS[path](r)}", f"  {text}"]; parts += [f"  {OWN[clock]}"] if clock in OWN and "(C" in readers("t", "x")[reader][1] else []; r.shuffle(parts)
    first = " = 0" if not text.count("assign y") and "always_latch if" not in text.split("y =")[0] else ""; y = "wire [3:0] y;" if "assign y" in text else f"reg [3:0] y{first};"
    before = "module Path(input s, input [3:0] w, input sel, output t, output [3:0] x);\n  /* verilator no_inline_module */\n  assign t = s ^ sel; assign x = w + {3'd0, sel};\nendmodule\n" if path == "module" else ""
    return (f"// {writer} {path} {reader} {clock} {how}\n{before}module {name}(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);\n"
            f"  {y} reg z = 0;\n" + "\n".join(parts) + f"\n  assign o = y; assign p = {{z, s, w{', t' if path != 'none' else ', 1' + chr(39) + 'b0'}}};\nendmodule\n")
