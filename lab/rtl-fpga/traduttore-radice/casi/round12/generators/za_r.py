"""reads of constants/params/vectors partly outside, beside wires that never change, in many contexts"""
import random


def one(s):
  r=random.Random(s); n=f"r{s}"; W=r.choice([5,8,13])
  P=r.getrandbits(W)|1<<(W-1)
  base=lambda: r.choice(["P","P","a","L","t0","t1","S.f"])
  def rd():
    b=base(); w=r.choice([1,2,3,7]); at=r.choice([W-1,W-2,W,W+1,W-w+1])
    return r.choice([f"{b}[{at} +: {w}]",f"{b}[{at}+{w-1}:{at}]" , f"{b}[k0 +: {w}]", f"{b}[a[3:0]]", f"{b}[k1]"])
  leaf=lambda: r.choice(["a","b","t0","t1","k0","k1","P","b[1]","t0[0]","a[2]","1'b1","3'd5"])
  def ex(d):
    if d==0: return r.choice([rd,rd,leaf])()
    o=r.choice(["+","-","^","|","&","==","!=","<",">=","?","*",">>","<<","cat","red","!","&&","||","rep","sg"])
    if o=="?": return f"({ex(d-1)} ? {ex(d-1)} : {ex(d-1)})"
    if o=="cat": return f"{{{ex(d-1)}, {ex(d-1)}}}"
    if o=="rep": return f"{{2{{{ex(d-1)}}}}}"
    if o=="red": return f"({r.choice(['&','|','^','~|','~&'])}{ex(d-1)})"
    if o=="!": return f"(!{ex(d-1)})"
    if o=="sg": return f"$signed({ex(d-1)})"
    if o in(">>","<<"): return f"({ex(d-1)} {o} {r.choice([1,2,'b[1:0]','k1[1:0]'])})"
    return f"({ex(d-1)} {o} {ex(d-1)})"
  st=[]
  for k in range(3):
    st.append(r.choice([f"y{k} <= {ex(2)};",f"y{k} <= {ex(3)};",f"if ({ex(2)}) y{k} <= {ex(1)}; else y{k} <= b;",f"case ({ex(1)}) {ex(1)}: y{k} <= a; {ex(1)}: y{k} <= ~a; default: y{k} <= {ex(1)}; endcase",f"y{k}[{r.randrange(4)}] <= {ex(2)};",f"y{k} <= fu({ex(1)}, {ex(1)});"]))
  return n,f"""module {n}s(input [{W-1}:0] i, input [3:0] q, output [{W-1}:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module {n}(input clk, input [{W-1}:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [{W-1}:0] P = {W}'d{P}; localparam logic [{W-1}:0] L = {W}'d{r.getrandbits(W)};
  wire [{W-1}:0] t0 = {W}'d{r.choice([0,r.getrandbits(W)])}; wire [{W-1}:0] t1; wire [3:0] k0 = 4'd{r.choice([0,W-1,W-2,W-1])}, k1;
  {n}s u({W}'d{r.getrandbits(W)}, 4'd{r.choice([1,W-1,W,2])}, t1, k1);
  struct packed {{logic e; logic [{W-1}:0] f;}} S; assign S = {{1'b1, a}};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {ex(2)};
  always_ff @(posedge clk) begin {' '.join(st)} end
endmodule
"""

def make(name, r): n, text = one(r.getrandbits(40)); return text.replace(n, name)
