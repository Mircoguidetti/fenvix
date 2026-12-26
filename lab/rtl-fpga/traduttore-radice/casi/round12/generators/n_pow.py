"""narrow powers in every use, exponents of any width; a base with a sign never goes together with something that has none, because there the standard and Verilator do two things (note POWER of standard.py)"""
import random, re
def make(name, r):
    e=r.choice([4,8,16,32,33,40,64,65,100]); w=r.choice([3,4,5,8,13,15,16,31,32]); b=r.choice(["2","3","a","-2","s"]); p=f"({b} ** e)"
    F=["{p} >>> {k}","{p} >> {k}","({p} - w) >>> {k}","({p} - w) >> {k}","-{p}","~{p}","{p} + a","({p} > a) + 1","{p} == a","{p}[0] ? a : s","{{2{{16'({p})}}}}","|{p}","$signed({p}) >>> {k}","64'({p})","{p} / 3","{p} % 5","({p} * a) >>> {k}","{p} < s","({p} ^ s) >>> {k}","$countones({p})","({p} | a) >> {k}"]
    F=[f for f in F if "{p}[0]" not in f]; L=[]; o=[]
    for i in range(6):
        f=r.choice(F); f=re.sub(r"\ba\b","s",f) if b in ("-2","s") else f; x=f.format(p=p,k=r.choice([1,7,31,32,62])); g=r.choice(["logic","logic signed"]); n=r.choice([1,8,15,32,33,64,70]); o.append(f"output {g} [{n-1}:0] o{i}")
        if r.random()<.3 and n>1:   # the power as it is, in a part of a register that is written under a condition: its base and the result have different bits in the C++
            m=r.randint(1,n); q=f"{'s' if b not in ('s','-2') and r.random()<.5 else b} ** e"; q=q.replace("a **","s **"); L.append(f"always_ff @(posedge clk) begin if (a[0]) o{i}[{m-1}:0] <= {q};"+(f" o{i}[{n-1}:{m}] <= a;" if m<n else "")+" end"); continue
        L.append(f"assign o{i} = {x};" if r.random()<.5 else f"always_ff @(posedge clk) o{i} <= {x};" if r.random()<.6 else f"always_comb if ({x}) o{i} = a; else o{i} = s;")
    return f"//C clk=2\nmodule {name}(input clk, input {r.choice(['','signed '])}[{e-1}:0] e, input [{w-1}:0] a, input signed [{w-1}:0] s, input signed [2:0] w, {', '.join(o)});\n"+"\n".join(L)+"\nendmodule\n"
if __name__=="__main__":
    import sys
    for s in range(int(sys.argv[1]),int(sys.argv[2])): open(f"gp{s}.sv","w").write(make(f"gp{s}", random.Random(s)))
