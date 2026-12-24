"""mom2: other ways of writing a signal in front of other ways of reading it (none of those of gen_moments), all the combinations in a shuffled order; the variants that
gen_moments leaves to chance (= or <=, edge) are combinations here"""
import random

NEXT = ["en", "~s", "s ^ en", "d[0] & sel", "sel", "s | d[1]"]; WORD = ["d", "w + d", "w ^ e", "{w[2:0], en}", "e", "w + 1"]


def on(ev, h, r, more="", h2=None): return f"always @({ev}) {more}begin s {h} {r.choice(NEXT)}; w {h2 or h} {r.choice(WORD)}; end"


REG = "reg s = 0; reg [3:0] w = 0;"
RST = lambda h, r, sig="rst_n": f"if (!{sig}) begin s {h} {r.choice('01')}; w {h} {r.randrange(16)}; end else "
WR = {}
for h in ("=", "<="):
    q = "B" if h == "=" else "N"
    WR |= {
        "both" + q: lambda r, h=h: f"{REG} {on('posedge clk or negedge clk', h, r)}",
        "edge" + q: lambda r, h=h: f"{REG} {on('edge clk', h, r, 'if (d[2]) ')}",
        "input" + q: lambda r, h=h: f"{REG} {on('posedge sel', h, r)}",
        "div2" + q: lambda r, h=h: f"{REG} reg v1 = 0, v2 = 0; always @(posedge clk) v1 <= ~v1; always @(posedge v1) v2 <= ~v2; {on('posedge v2', h, r)}",
        "icg" + q: lambda r, h=h: f"{REG} reg lg; always_latch if (!clk) lg = en; wire gk = clk & lg; {on('posedge gk', h, r)}",
        "icgneg" + q: lambda r, h=h: f"{REG} reg lg; always_latch if (clk) lg = en; wire gk = clk | lg; {on('negedge gk', h, r)}",
        "sr" + q: lambda r, h=h: f"{REG} {on('posedge en or negedge rst_n', h, r, RST(h, r))}",
        "mux" + q: lambda r, h=h: f"{REG} wire mk = sel ? clk : clk2; {on('posedge mk', h, r)}",
        "inv" + q: lambda r, h=h: f"{REG} wire nk = ~clk; {on(r.choice(['posedge nk', 'negedge nk']), h, r)}",
        "iff" + q: lambda r, h=h: f"{REG} {on('posedge clk iff e[0]', h, r)}",
        "fall" + q: lambda r, h=h: f"{REG} {on('negedge clk or negedge rst_n', h, r, RST(h, r))}",
        "other" + q: lambda r, h=h: f"{REG} {on('posedge clk2 or negedge rst_n', h, r, RST(h, r))}",
        "syncrst" + q: lambda r, h=h: f"{REG} reg r1 = 0, r2 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) {{r2, r1}} <= 0; else {{r2, r1}} <= {{r1, 1'b1}}; {on('posedge clk or negedge r2', h, r, RST(h, r, 'r2'))}",
        "chain" + q: lambda r, h=h: f"{REG} reg [3:0] a = 0; always @(posedge clk) a {h} a + d; always @(posedge clk) begin s {h} a[0] ^ en; w {h} a ^ e; end",
        "child" + q: lambda r, h=h: f"wire s; wire [3:0] w; Wr{q} wr0(clk, en, d, s, w);",
        "memk" + q: lambda r, h=h: f"reg [4:0] m0 [0:3]; reg vk = 0; always @(posedge clk) vk <= ~vk; always @(posedge vk) if (sel) m0[d[1:0]] {h} {{en, e}}; reg [1:0] ma = 0; always @(posedge clk) ma <= e[1:0]; wire s; wire [3:0] w; assign {{s, w}} = m0[ma];",
    }
WR |= {
    "mixBN": lambda r: f"{REG} {on('posedge clk', '=', r, '', '<=')}", "mixNB": lambda r: f"{REG} {on('posedge clk', '<=', r, '', '=')}",
    "latrst": lambda r: "reg s; reg [3:0] w; always_latch if (!rst_n) begin s = 0; w = 0; end else if (!clk) begin s = en; w = d; end",
    "latreg": lambda r: "reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (c[0]) begin s = c[1]; w = c ^ e; end",
    "latlat": lambda r: "reg s, s0; reg [3:0] w, w0; always_latch if (!clk) begin s0 = en ^ d[0]; w0 = d; end always_latch if (clk) begin s = s0; w = w0; end",
    "level": lambda r: "wire s = clk & en; reg [3:0] c = 0; always @(posedge clk) c <= c + d; wire [3:0] w = c ^ {4{clk}};",
    "count": lambda r: "reg [3:0] w = 0; always @(posedge clk) w <= w + 1; wire s = w[1];",
}
PA = {
    "none": lambda r: "",
    "wire": lambda r: f"wire t = s {r.choice('^&|')} {r.choice(['en', 'sel', 'w[1]', 'd[1]'])}; wire [3:0] x = w {r.choice('+^&')} {r.choice(['e', 'd', '{4{s}}'])};",
    "cases": lambda r: "reg t; reg [3:0] x; always @* begin case (w[1:0]) 0: begin t = s; x = e; end 1: begin t = ~s; x = w; end default: begin t = w[2] & s; x = w - 1; end endcase end",
    "gray": lambda r: "wire [3:0] x; assign x[3] = w[3]; assign x[2:0] = x[3:1] ^ w[2:0]; wire t = x[0] ^ s;",
    "child": lambda r: "wire t; wire [3:0] x; Pa pa0(clk, s, w, sel, t, x);",
}
CK = {"clk": "posedge clk", "fall": "negedge clk", "clk2": "posedge clk2", "dv": "posedge dv", "dw": "posedge dw", "gk": "posedge gz"}
OWN = {"dv": "reg dv = 0; always @(posedge clk) dv <= ~dv;", "dw": "reg dw = 0; always @(posedge clk) dw = ~dw;", "gk": "reg gl; always_latch if (!clk) gl = en | d[3]; wire gz = clk & gl;"}


def RD(t, x):
    return {
        "bothedges": (0, f"always @(posedge {t} or negedge {t}) y <- y + d;"),
        "threeway": (1, f"always @(C or posedge {t} or negedge rst_n) if (!rst_n) y <- 0; else if ({t}) y <- {x}; else y <- y + 1;"),
        "unchecked": (1, f"always @(C or posedge {t}) y <- y + {x};"),
        "caseen": (1, f"always @(C) case ({x}) 0, 3, 5: y <- y + 1; 7, 9, 10: y <- d; default: if ({t}) y <- {x}; endcase"),
        "gateof": (2, f"reg gg; always_latch if (!K) gg = {t}; wire gq = K & gg; always @(posedge gq) y <- y ^ {x};"),
        "latchreg": (1, f"reg cc = 0; always @(C) cc <- ~cc; reg [3:0] yy; always_latch if (cc) yy = {x}; assign y = yy;"),
        "memclk": (0, f"reg [3:0] mm [0:3]; always @(posedge {t}) mm[e[1:0]] <= {x}; assign y = mm[d[1:0]];"),
        "memtwo": (1, f"reg [3:0] mm [0:3]; always @(C) if ({t}) mm[{x}[1:0]] <- d; always @(posedge clk) if (en) mm[e[1:0]] <- {x}; assign y = mm[d[1:0]];"),
        "levelout": (0, f"assign y = {{clk & {t}, clk2 | {t}, clk ^ {x}[0], {t}}};"),
        "chained": (1, f"reg [3:0] y1 = 0; always @(C) y1 <- {x}; always @(posedge y1[0]) y <- y + y1;"),
        "past2": (1, f"always @(C) begin y <- $past({x}, 2); z <- $stable({t}) ^ $rose({x}[1]); end"),
        "iffneg": (1, f"always @(C iff !{x}[0] or negedge {t}) if (!{t}) y <- 9; else y <- y + {x};"),
        "sharedw": (1, f"always @(C) if (en) y <- {x}; always @(posedge clk) if ({t}) y <- d;"),
        "setreset": (1, f"always @(C or posedge {t} or posedge {x}[3]) if ({t}) y <- 0; else if ({x}[3]) y <- 15; else y <- d;"),
        "pieces": (1, f"always @(C) y[1:0] <- {x}[1:0] + y[1:0]; always @(posedge {t}) y[3:2] <- {x}[3:2];"),
        "arrayrst": (1, f"reg [3:0] aa [0:2]; integer i; always @(C or negedge {t}) if (!{t}) for (i = 0; i < 3; i = i + 1) aa[i] <- i; else aa[{x}[1:0]] <- d; assign y = aa[e[1:0]];"),
        "twoevents": (0, f"always @(negedge {t} or posedge {x}[0]) y <- {{y[2:0], {t}}};"),
        "childclk": (0, f"Rd rd0({t}, {x}, y);"),
        "toggleen": (1, f"reg p = 0; always @(C) p <- p ^ {t}; reg p1 = 0; always @(posedge clk) p1 <= p; always @(posedge clk) if (p ^ p1) y <- {x};"),
        "loadasync": (1, f"always @(C or posedge {t}) if ({t}) y <- {x} ^ e; else if (en) y <- y - 1;"),
    }


ALL = [(w, p, q, c, how) for w in WR for p in PA for q, (own, text) in RD("t", "x").items() for c in (CK if own == 1 else ["clk", "clk2", "dv", "dw"] if own == 2 else ["clk"]) for how in (("<=", "=") if "<-" in text else ("=",))]
random.Random(77).shuffle(ALL)
CHILD = {"WrB": "module WrB(input c, en, input [3:0] d, output reg s, output reg [3:0] w);\n /* verilator no_inline_module */ initial begin s = 0; w = 0; end always @(posedge c) begin s = s ^ en; w = w + d; end endmodule\n",
         "WrN": "module WrN(input c, en, input [3:0] d, output reg s, output reg [3:0] w);\n /* verilator no_inline_module */ initial begin s = 0; w = 0; end always @(posedge c) begin s <= s ^ en; w <= w + d; end endmodule\n",
         "Pa": "module Pa(input c, s, input [3:0] w, input sel, output t, output [3:0] x);\n /* verilator no_inline_module */ reg h = 0; always @(posedge c) h <= s; assign t = s ^ (sel & h); assign x = {w[0], w[3:1]}; endmodule\n",
         "Rd": "module Rd(input c, input [3:0] x, output reg [3:0] y);\n /* verilator no_inline_module */ always @(posedge c) y <= y + x; endmodule\n"}


def module(name, r):
    seed = int(name.split("_")[-1]); w, p, q, c, how = ALL[seed % len(ALL)]; a = ("s", "w") if p == "none" else ("t", "x"); own, text = RD(*a)[q]
    text = text.replace("<-", how).replace("(C", f"({CK[c]}").replace("K", c); parts = [WR[w](r), PA[p](r), text] + ([OWN[c]] if c in OWN else []); r.shuffle(parts)
    first = "" if "assign y" in text or q == "childclk" else " = 0"; y = "wire [3:0] y;" if first == "" else f"reg [3:0] y{first};"
    body = "\n".join("  " + x for x in parts); before = "".join(t for n, t in CHILD.items() if n + " " in body)
    return f"// {w} {p} {q} {c} {how}\n{before}module {name}(input clk, clk2, rst_n, en, sel, input [3:0] d, e, output [3:0] o, output [6:0] p_);\n  {y} reg z = 0;\n{body}\n  assign o = y; assign p_ = {{z, {', '.join(a)}, 1'b0}};\nendmodule\n"
