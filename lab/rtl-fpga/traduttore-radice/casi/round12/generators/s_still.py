"""s_wide with the inputs that never change: wires with a constant, that the usual Verilator folds and -O0 does not"""
import re, s_wide
def make(name, r):
    t=s_wide.make(name,r); L=t.split("\n"); head=L[1]; ins=re.findall(r"input (signed )?\[(\d+):0\] (\w)",head)
    keep=r.choice(ins)[2] if r.random()<.6 else None; new="//C clk=2"
    out=[]; ports="input clk"
    for s,w,n in ins:
        w=int(w)+1
        if n==keep: ports+=f", input {s}[{w-1}:0] {n}"
        else: x=r.choice([0,1,(1<<w)-1,1<<w-1,r.getrandbits(w),r.getrandbits(w),w,3])&(1<<w)-1; out.append(f"wire {s}[{w-1}:0] {n} = {w}'h{x:x};")
    if keep is None: ports+=", input z"
    L[1]=f"module {name}({ports}, output logic [63:0] o0, o1, o2, output logic [99:0] o3);\n"+"\n".join(out); return "\n".join(L)
