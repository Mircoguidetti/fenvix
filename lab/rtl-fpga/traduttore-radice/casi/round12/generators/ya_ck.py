"""clocks, gates and resets that come out of arrays, memories and fields"""
def make(name, r):
    two = r.random() < .5; ck = "clk=2" if not two else r.choice(["clk=2,ck2=6@1", "clk=2,ck2=2", "clk=4,ck2=6", "clk=2,ck2=10@3"])
    t = [f"//C {ck}", f"module {name}(input clk, {'input ck2, ' if two else ''}input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);"]
    st = r.choice(["reg g [0:3];", "reg [3:0] g;", "reg [1:0] g [0:1];", "struct packed {logic x; logic [2:0] y;} g;"]); G = ["g[0]", "g[1]", "g[3]"] if st == "reg g [0:3];" else ["g[0]", "g[2]", "g[w]"] if "[3:0] g" in st and "struct" not in st else ["g[0][1]", "g[1][0]", "g[u[0]][0]"] if "[0:1]" in st else ["g.x", "g.y[1]", "g.y[w]"]
    if st == "reg g [0:3];": G.append("g[u]")
    n = "g." if 0 else ""
    c0, c1 = "clk", "ck2" if two else "clk"; edge = lambda: r.choice(["posedge", "posedge", "negedge"])
    whole = ["g.x"] if "struct" in st else None
    t.append(f"  {st} reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;")
    dst = r.sample(G[:3] if "g[w]" not in G and "g.y[w]" not in G else G, 2); eq = r.choice(["<=", "<=", "="])
    c = r.choice([c0, c1]); t.append(f"  always @({edge()} {c}{r.choice(['', ' or posedge rst'])}) " + "begin " + " ".join(f"{x} {eq} {r.choice(['en', 'd[0]', '~' + x, 'en ^ d[1]', 'q0[0]', 'm[w][0]'])};" for x in dst) + " end" if "rst" not in "x" else "")
    if "or posedge rst" in t[-1]: t[-1] = t[-1].replace("begin ", "if (rst) begin " + " ".join(f"{x} {eq} 0;" for x in dst) + " end else begin ", 1)
    t.append(f"  always_latch if ({r.choice(['!'+c0, '!'+c1, c0, dst[0], 'm[u][0]', '!' + dst[1]])}) l = {r.choice(['en', dst[0], 'm[w][1]', 'd[2]', '^q1', 'b[0]'])};")
    t.append(f"  always_latch if ({r.choice(['!'+c0, '!'+c1, 'l', dst[1], 'en'])}) l2 = {r.choice(['en', dst[0], 'm[w][2]', 'd[3]', 'l', 'b[1]'])};")
    gate = r.choice([f"{c0} & l", f"{c1} & l2", dst[0], dst[1], f"{c0} | l2", f"l ? {c0} : {c1}", f"{c1} & {dst[0]}"]); t.append(f"  wire k = {gate};")
    t.append(f"  always @({edge()} {r.choice([c0, c1, 'k'])}) begin m[w] <= {r.choice(['d', 'm[u] + d', 'q0', 'b'])}; if ({r.choice(['en', 'l', 'd[0]'])}) m[u] <= {r.choice(['~d', 'q1', 'm[w]'])}; end")
    iff = lambda: r.choice(["", "", f" iff {r.choice(['en', dst[0], 'l', 'm[u][3]'])}"])
    t.append(f"  always @({edge()} {r.choice(['k', 'k', dst[0], dst[1]])}{iff()}) q0 <= {r.choice(['d', 'm[w]', 'q1 + 1', 'q0 + 1', 'b'])};")
    t.append(f"  always @({edge()} {r.choice(['k', c0, c1, dst[1]])}{iff()}) q1 <= {r.choice(['d', 'm[u]', 'q0 ^ q2', 'q1 + d', 'b'])};")
    rs = r.choice(["", " or posedge rst", " or negedge l", f" or posedge {dst[0]}"]); act = {"": "", " or posedge rst": "if (rst) q2 <= 3; else ", " or negedge l": "if (!l) q2 <= 0; else "}.get(rs, f"if ({dst[0]}) q2 <= 9; else ")
    t.append(f"  always @(posedge {r.choice([c0, c1, 'k'])}{rs}) {act}q2 <= {r.choice(['q2 + d', 'm[w]', 'q0', 'b'])};")
    t.append(f"  always @(posedge {r.choice([c0, c1])}) b {r.choice(['<=', '='])} {r.choice(['d', 'b + 1', 'q1', 'm[u]'])};")
    t.append(f"  assign y = {r.choice(['m[u]', '{l,l2,k,en}', 'b ^ q0'])}; endmodule\n"); return "\n".join(t)
