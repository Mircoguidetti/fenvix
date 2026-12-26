"""random writes with an index that may be out, with guards, in many places"""
import random


def one(s):
  r=random.Random(s); n=f"w{s}"; W=r.choice([3,4,5,8,12,16,20])
  aw=r.choice([2,3,4,5,6,12]); 
  decl=r.choice(["v1","v2","mem","strf","off"])
  K=r.choice([0,1,2,3]); lo=r.choice([0,1,2,3]); hi=lo+r.randrange(1,5)
  if hi>=aw: hi=aw-1
  if lo>hi: lo=hi
  idx=r.choice([f"ad[{hi}:{lo}]",f"ad[{hi}:{lo}]",f"ad",f"ad + {K}",f"ad - {K}",f"{{ad[{lo}],ad[{hi}:{lo}]}}",f"{{1'b0,ad[{hi}:{lo}]}}",f"ad >> {K}",f"ad * {K+1}",f"ad ^ {K}",f"ad % {W+K}",f"g + ad[{hi}:{lo}]", f"IX", f"IX + g", f"4'(ad + g)", "$unsigned(ad)", "f(ad)", "flx", f"{{ad[{hi}:{lo}], g[0]}}"])
  lim=r.choice([W,W,W-1,W+1,W//2+1])
  gx=r.choice([idx,idx,"ad",f"ad[{hi}:{lo}]"])
  guard=r.choice(["",f"if ({gx} < {lim}) ",f"if (!({gx} >= {lim})) ",f"if ({gx} <= {lim} && e) ",f"if ({gx} != {lim}) ", f"if (e || {gx} < {lim}) ",f"if ({gx} >= {K} && {gx} < {lim}) ", f"if ({{{gx}, 1'b0}} < {2*lim}) "])
  tgt={"v1":"v","v2":"v","mem":"v","mem2":"v","strf":"st.p","off":"v"}[decl]
  d={"v1":f"logic [{W-1}:0] v;","off":f"logic [{W+1}:2] v;","v2":f"logic [{W-1}:0][1:0] v;","mem":f"logic [3:0] v [{W}];","mem2":f"logic [3:0] v [2][{W}];","strf":f"struct packed {{logic [2:0] h; logic [{W-1}:0] p; logic t;}} st;"}[decl]
  sel={"v1":f"[{idx}]","off":f"[{idx}]","v2":f"[{idx}]"+"","mem":f"[{idx}]"+r.choice(["","[1:0]","[ad[0]]"]),"mem2":f"[e][{idx}]","strf":f"[{idx}]"}[decl]
  copies=r.choice([1,1,2,3]); clr={"v1":"v <= '0;","off":"v <= '0;","v2":"v <= '0;","strf":"st <= '0;"}.get(decl,f"for (int q = 0; q < {W}; q++) "+("v[q] <= '0;" if decl=="mem" else "begin v[0][q] <= '0; v[1][q] <= '0; end"))
  out={"v1":"32'(v)","off":"32'(v)","v2":"32'(v)","strf":"32'(st)"}.get(decl)
  if out: comb=f"assign y = {out};"
  else:
    e="v[q]" if decl=="mem" else "(v[0][q] ^ (v[1][q] << 1))"
    comb="assign y = "+" ^ ".join("({28'd0,"+e.replace("[q]",f"[{q}]")+"} << "+str(q*5%28)+")" for q in range(W))+";"
  pars=[r.choice([0,1,2,W-1,W,W+2]) for _ in range(copies)]
  leaf=f"""module {n}l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [{aw-1}:0] ad, input [3:0] d, output logic [31:0] y);
  {d}
  typedef struct packed {{logic [1:0] z; logic [{aw-1}:0] x;}} F; F fl; assign fl = {{2'd1, ad}}; wire [{aw-1}:0] flx = fl.x;
  function automatic logic [{aw}:0] f(input logic [{aw-1}:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin {clr} end
    else begin {guard}{tgt}{sel} <= d; end
  {comb}
endmodule
"""
  ways=r.choice(["inst","gen"])
  if ways=="inst": body="\n".join(f"  {n}l #(.IX({p}),.g({k})) u{k}(clk, rst, e, ad ^ {k}, d, y[{32*k} +: 32]);" for k,p in enumerate(pars))
  else: body=f"  genvar k; generate for (k = 0; k < {copies}; k = k + 1) begin : G {n}l #(.IX(k*{pars[0]}),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate"
  top=f"module {n}(input clk, input rst, input e, input [{aw-1}:0] ad, input [3:0] d, output [31:0] z);\n  wire [{32*copies-1}:0] y;\n{body}\n  assign z = "+" ^ ".join(f"{{y[{32*k+31}:{32*k}],y[{32*k+31}:{32*k}]}} >> {k*5}" for k in range(copies))+";\nendmodule\n"
  return n,leaf+top

def make(name, r): n, text = one(r.getrandbits(40)); return text.replace(n, name)
