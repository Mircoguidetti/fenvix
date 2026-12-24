"""combinational processes whose conditions, indexes and case selectors are variables that the process itself writes, maybe later"""
def module(name, r):
    k = r.random(); arr = k < 0.3
    T = ["t", "u"]
    def val():
        return r.choice(("a", "b", "a", "b", "a ^ b", "t", "u", "y", "{a[0], b[1]}", "t & u", "t + a", "(t == u) ? a : b", "s ? t : b", "t[c] ? a : b", "2'd0", "2'd2"))
    def cond(): return r.choice(("s", "c", "s", "c", "t[0]", "u[1]", "t == 2'd1", "s & t[1]", "|u", "y[0]", "t[c]", "t == u"))
    def stmt(d):
        x = r.random()
        if d and x < 0.4: return f"if ({cond()}) begin {block(d-1)} end" + (f" else begin {block(d-1)} end" if r.random() < 0.6 else "")
        if d and x < 0.5: return f"case ({r.choice(('t', 'u', 'a', '{s,c}'))}) 2'd0: begin {block(d-1)} end 2'd1: begin {block(d-1)} end" + (f" default: begin {block(d-1)} end" if r.random() < 0.7 else "") + " endcase"
        v = r.choice(("t", "u", "t", "u", "y", "y", "z"))
        if x < 0.62: return f"{v}[{r.choice('01c')}] = {r.choice(('a[0]', 'b[1]', 's', 't[0]', 'u[1]'))};"
        return f"{v} = {val()};"
    def block(d): return " ".join(stmt(d) for _ in range(r.choice((1, 1, 2, 3))))
    first = {0: "", 1: "y = a; z = b; ", 2: "t = a; ", 3: "y = 0; z = 0; "}[r.randrange(4)]
    last = r.choice(("", "t = b;", "u = a;", "t = b; u = a;", "t = a ^ b; u = b;"))
    other = r.choice(("", "", "always @(posedge clk) r1 <= y;")); body = first + block(2) + " " + block(2) + " " + last
    return (f"""module {name}(input clk, input s, c, input [1:0] a, b, output [9:0] o);
  logic [1:0] t, u, y, z, r1;
  always @* begin {body} end
  {other}
  assign o = {{y, z, {'t, u' if r.random() < 0.5 else 'y, z'}, r1}};
endmodule
""", "clk=2")
