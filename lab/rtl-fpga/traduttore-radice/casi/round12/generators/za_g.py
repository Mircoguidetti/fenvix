"""indexes of a `generate for` and of constant functions"""
import random


def one(s):
  r=random.Random(s); n=f"g{s}"; W=r.choice([3,4,5,6,8]); N=r.choice([2,3,4,5])
  def ix(): return r.choice([f"g + {r.randrange(4)}",f"g * {r.randrange(1,4)}",f"{W-1} - g",f"{r.randrange(N)} - g",f"g",f"3'(g * 2)",f"L",f"L + 1",f"T[g*3 +: 3]",f"g ^ {r.randrange(8)}",f"(g > 1) ? g : g + {W-1}",f"g << 1",f"$clog2(g + 3)",f"fn(g)",f"-g",f"{W} - 1 - L", f"3'd{r.randrange(8)}", f"4'd{r.randrange(16)}"])
  def st(k):
    kind=r.choice(["bit","part","mem","row","fld","pk"])
    e=r.choice(["d[g]","d[0] ^ e","e"]); i=ix(); gd=r.choice(["","",f"if ({i} < {W}) ","if (e) ",f"if (g < {W-1}) "])
    if kind=="bit": return "bit",f"{gd}v{k}[{i}] <= {e};",f"logic [{W-1}:0] v{k};",f"v{k}"
    if kind=="part": return kind,f"{gd}v{k}[{i} +: 2] <= {{e, {e}}};",f"logic [{W-1}:0] v{k};",f"v{k}"
    if kind=="mem": return kind,f"{gd}v{k}[{i}] <= {{e, {e}}};",f"logic [1:0] v{k} [{W}];","{"+",".join(f"v{k}[{q}]" for q in range(W))+"}"
    if kind=="row": return kind,f"{gd}v{k}[{i}] <= {{e, {e}}};",f"logic [{W-1}:0][1:0] v{k};",f"v{k}"
    if kind=="fld": return kind,f"{gd}v{k}.p[{i}] <= {e};",f"struct packed {{logic [2:0] h; logic [{W-1}:0] p; logic [1:0] t;}} v{k};",f"v{k}"
    return kind,f"{gd}v{k}[{i}] <= {e};",f"logic [{W+1}:2] v{k};",f"v{k}"
  ds=[];body=[];outs=[]
  for k in range(3):
    _,a,b,c=st(k); ds.append("  "+b); body.append(a); outs.append(f"  assign o{k}[32*g +: 32] = {c};" if "mem" else "")
  up=r.random()<.7
  loop=f"for (g = 0; g < {N}; g = g + 1)" if up else f"for (g = {N-1}; g >= 0; g = g - 1)"
  one=r.random()<.5   # one process per round
  T=r.getrandbits(3*N)
  procs="".join(f"    always @(posedge clk) begin {b} end\n" for b in body) if one else f"    always @(posedge clk) begin {' '.join(body)} end\n"
  return n,f"module {n}(input clk, input e, input [7:0] d, output [{32*N-1}:0] o0, output [{32*N-1}:0] o1, output [{32*N-1}:0] o2);\n  localparam [{3*N-1}:0] T = {3*N}'d{T};\n  function automatic integer fn(input integer q); fn = (q * 3) % {W+1}; endfunction\n\n  genvar g; generate {loop} begin : B\n    localparam L = g * 2 % {W+1};\n"+"\n".join(ds)+f"\n{procs}"+"\n".join(outs)+"  end endgenerate\nendmodule\n"

def make(name, r): n, text = one(r.getrandbits(40)); return text.replace(n, name)
