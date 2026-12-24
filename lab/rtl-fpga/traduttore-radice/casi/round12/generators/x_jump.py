"""arrays and vectors written on different paths, with jumps, conditions on the variables themselves"""
def module(name, r):
    edge = r.random() < 0.6; n = r.choice((2, 2, 3, 4)); w = r.choice((1, 2, 4)); ib = 1 if n == 2 else 2
    op = lambda: r.choice(("<=", "<=", "=")) if edge else "="
    asg = {"q": op(), "p": op(), "t": "=", "v": op()}
    ins = ["a", "b", "c", "d"]
    def idx(): return str(r.randrange(n)) if r.random() < 0.8 else r.choice(("i", "j"))
    def cond(dep):
        x = r.random()
        if dep and x < 0.15: return "v[%d]" % r.randrange(4)
        if dep and x < 0.3: return "t[%s]%s" % (idx(), "[0]" if w > 1 else "")
        return r.choice(ins + ["(a & b)", "(c | d)", "!a", "(i == 0)", "s == 1", "s == 2"])
    def val(dep):
        x = r.random()
        if dep and x < 0.25: return "t[%s]" % idx()
        if dep and x < 0.35: return "p[%s]" % idx()
        return r.choice(("x", "y", "~x", "x ^ y", str(r.randrange(1 << w)), "x + 1"))
    def stmt(depth, jump, dep):
        x = r.random()
        if x < 0.32 and depth: 
            e = " else begin " + block(depth - 1, jump, dep) + " end" if r.random() < 0.5 else ""
            return f"if ({cond(dep)}) begin {block(depth - 1, jump, dep)} end{e}"
        if x < 0.38 and depth:
            return "case (s) " + " ".join(f"{k}: begin {block(depth - 1, jump, dep)} end" for k in ("0", "1", "2")) + (f" default: begin {block(depth - 1, jump, dep)} end" if r.random() < 0.7 else "") + " endcase"
        if x < 0.45 and depth and jump != "for":
            return f"for (int k = 0; k < {n}; k++) begin {block(depth - 1, 'for', dep).replace('[0]', '[k]') if r.random() < .8 else block(depth-1,'for',dep)} end"
        if x < 0.55 and jump: return {"for": r.choice(("break;", "continue;")), "blk": "disable blk;", "ret": "return;"}[jump]
        arr = r.choice(("q", "p", "t", "t", "v"))
        if arr == "v": return f"v[{r.randrange(4)}] {asg['v']} {r.choice(ins)};" if r.random() < 0.7 else f"v {asg['v']} {{a,b,c,d}};"
        if w > 1 and r.random() < 0.12: b = r.randrange(w); return f"{arr}[{idx()}][{b}] {asg[arr]} {r.choice(ins)};"
        if r.random() < 0.08: return f"{arr} {asg[arr]} '{{{', '.join(val(dep) for _ in range(n))}}};"
        return f"{arr}[{idx()}] {asg[arr]} {val(dep)};"
    def block(depth, jump, dep):
        out = []
        for _ in range(r.choice((1, 2, 2, 3))):
            s = stmt(depth, jump, dep); out.append(s)
            if s in ("break;", "continue;", "disable blk;", "return;"): break
        return " ".join(out)
    dep = edge or r.random() < 0.5
    init = "" if edge or r.random() < 0.3 else " ".join([*(f"{z}[{k}] = {val(False)};" for z in "qpt" for k in range(n)), "v = 0;"]) + " "
    kind = r.choice(("blk", "ret", "ret")); body = block(3, kind, dep) + " " + block(3, kind, dep) + " " + block(2, kind, dep)
    if kind == "blk": proc, task = f"begin {init}begin : blk {body} end y1 {'<=' if edge else '='} {val(dep)}; end", ""
    else: proc, task = f"begin {init}go(); y1 {'<=' if edge else '='} {val(dep)}; end", f"  task automatic go; {body} endtask\n"
    outs = ", ".join([f"{z}[{k}]" for z in "qpt" for k in range(n)] + ["v", "y1"]); total = 3 * n * w + 4 + w
    sens = "always @(posedge clk)" if edge else "always @*"
    return (f"""module {name}(input clk, input a, b, c, d, input [1:0] s, input [{ib-1}:0] i, j, input [{w-1}:0] x, y, output [{total-1}:0] o);
  logic [{w-1}:0] q [0:{n-1}]; logic [{w-1}:0] p [0:{n-1}]; logic [{w-1}:0] t [0:{n-1}]; logic [3:0] v; logic [{w-1}:0] y1;
{task}  {sens} {proc}
  assign o = {{{outs}}};
endmodule
""", "clk=2")
