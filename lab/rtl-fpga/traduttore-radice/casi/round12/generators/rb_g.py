"""reader B, sixth pass: a circuit of another generator, twice, with some of its inputs tied to a constant by the module around it, as when a block is used only in part"""
import importlib, re
def make(name, r):
    base=r.choice(["rb_a","rb_a","rb_e","b_gr","b_gs","b_gt"]) ; m=importlib.import_module("rb_a" if base=="b_gr" else base); t=m.make(name+"_in", r); head,_,rest=t.partition("\n") if t.startswith("//C ") else ("//C clk=2@0","",t)
    ck=[x.split("=")[0] for x in head[4:].split()[0].split(",")]; rst=head[4:].split()[1:]
    g=re.search(r"module "+name+r"_in\s*(?:#\([^)]*\))?\s*\((.*?)\);",rest,re.S); ports=[]; d=ty=None
    for x in re.split(r",(?![^\[]*\])",g.group(1)):
        q=re.match(r"\s*(input|output)?\s*((?:logic|reg|wire|signed|\s)*(?:\[[^\]]*\])?)\s*(\w+)\s*$",x)
        if not q: return t
        if q.group(1): d,ty=q.group(1),q.group(2)
        elif q.group(2).strip(): ty=q.group(2)
        ports.append((d,re.sub(r"logic|reg|wire","",ty).strip(),q.group(3)))
    if r.random()<.5: rest=re.sub(r"\n(logic|reg) \[(\d+):0\] (\w+);",lambda k:k.group(0)+(f" initial {k.group(3)} = {r.randrange(1<<min(int(k.group(2))+1,16))};" if r.random()<.5 else ""),rest)
    def inst(k):
        c=[]
        for d,ty,n in ports:
            w=int(re.search(r"\[(\d+)",ty).group(1))+1 if "[" in ty else 1
            if d=="output": c.append(f".{n}({n}{k})")
            elif n in ck or r.random()<.45: c.append(f".{n}({n})")
            elif n in rst: c.append(f".{n}({r.choice([n,chr(49)+chr(39)+'b1'])})")
            else: c.append(f".{n}({w}'d{r.randrange(1<<min(w,16))})" if r.random()<.7 or w<3 else f".{n}({{{n}[{w-1}:1],1'b{r.randrange(2)}}})")
        return f" {name}_in u{k}({', '.join(c)});\n"
    P=[f"input {ty} {n}" for d,ty,n in ports if d=="input"]+[f"output {ty} {n}{k}" for k in (0,1) for d,ty,n in ports if d=="output"]
    return f"{head}\n{rest}\nmodule {name}({', '.join(P)});\n{inst(0)}{inst(1)}endmodule\n"
