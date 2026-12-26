"""guards of an index, chains of `else if`"""
import random


def one(s):
  r=random.Random(s); n=f"p{s}"; W=r.choice([6,8,12,16]); iw=r.choice([3,4])
  def ix(d=2):
    if d==0: return r.choice(["i","i","j","i[1:0]",f"i[{iw-1}:1]","{i[0],i[1]}","k"])
    o=r.choice(["+","-","cat","cat3","&","|","^","*","%","/","?",">>","<<","sg","dup","~"])
    a,b=ix(d-1),ix(d-1); c=r.randrange(1,8)
    return {"cat":f"{{{a}, {b}}}","cat3":f"{{{a}, 1'b{r.randrange(2)}, {a}}}","?":f"({cond(d-1)} ? {a} : {b})","sg":f"$signed({a})","dup":f"{{2{{{a}}}}}","~":f"(~{a})","%":f"({a} % {c})","/":f"({a} / {c})","*":f"({a} * {c})",">>":f"({a} >> {c%3})","<<":f"({a} << {c%3})"}.get(o,f"({a} {o} {r.choice([b,str(c),f'3{chr(39)}d{c}'])})")
  def cond(d=1):
    x=r.random()
    if d and x<.45: return f"({cond(d-1)} {r.choice(['&&','||'])} {cond(d-1)})"
    if d and x<.55: return f"!{cond(d-1)}"
    a=ix(r.choice([0,1,1])); k=r.choice([r.randrange(16),f"{iw+2}'d{r.randrange(16)}",f"$signed(4'd{r.randrange(16)})"]); o=r.choice(["<","<=",">",">=","==","!="])
    if r.random()<.25: a=f"$signed({a})"
    return f"({a} {o} {k})" if r.random()<.85 else f"({k} {o} {a})"
  tg=lambda: r.choice([f"v[{r.choice(['i','i',ix(1),'j'])}]",f"v[{r.choice(['i','j'])} +: {r.choice([2,3])}]",f"v[{r.randrange(W)}]",f"v[{r.choice(['i','j'])}[1:0]]"])
  ps=[]
  for p in range(r.choice([2,2,3])):
    chain=[f"if ({cond(2)}) {tg()} {'<='} {r.choice(['e','d','~d',ix(1)])};" for _ in range(r.randrange(1,4))]
    ps.append(f"  always @(posedge clk) begin " + (" else ".join(chain) if r.random()<.6 else " ".join(chain))+" end")
  m=f"  logic [3:0] m [{r.choice([5,8])}]; always @(posedge clk) begin if ({cond(2)}) m[{r.choice(['i','j'])}] <= d; {r.choice(['if','else if'])} ({cond(1)}) m[{ix(1)}] <= ~d; q <= m[j]; end"
  return n,f"module {n}(input clk, input [{iw-1}:0] i, input [{iw-1}:0] j, input [1:0] k, input [3:0] d, input e, output logic [{W-1}:0] v, output logic [3:0] q);\n"+"\n".join(ps)+"\n"+m+"\nendmodule\n"

def make(name, r): n, text = one(r.getrandbits(40)); return text.replace(n, name)
