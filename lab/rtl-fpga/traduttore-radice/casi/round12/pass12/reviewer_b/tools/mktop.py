"""a chip made of all the modules of some files: inputs come from one wide register, outputs are xored into registers"""
import re,sys
n=int(sys.argv[1]); out=sys.argv[2]; src=""; mods=[]
for f in sys.argv[3:]:
    s=open(f).read(); src+=s+"\n"; tops=re.findall(r"//T (\w+)",s)
    for t in tops:
        m=re.search(r"module\s+"+t+r"\b(.*?)\)\s*;",s,re.S)
        mods.append(t)
import subprocess,json,os,glob
open(out,"w").write(src)
top=["module chip(input logic clk, rst_n, input logic [31:0] di, input logic [5:0] sel, output logic [31:0] o);"," logic [2047:0] sh; always_ff @(posedge clk) sh <= {sh[2015:0], di ^ {sh[31:0]}<<1};"," logic [31:0] res [64];"]
sys.path.insert(0,"/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"); import tree,tempfile,shutil
k=0; pos=0
for c in range(n):
    for t in mods:
        d=tempfile.mkdtemp()
        try: tree.verilator([out],t,d); T=tree.load(d,([out],t,()))
        except Exception as e: print("skip",t,str(e)[:80]); shutil.rmtree(d); continue
        ins,outs=[],[]
        for v,(nm,q) in T.variables.items():
            if q.get("isPrimaryIO"): w=T.shape(q["dtypep"]); (ins if q["direction"]=="INPUT" else outs).append((nm.strip().split(".")[-1],w.width,w.dims))
        shutil.rmtree(d)
        if any(x[2] for x in ins+outs): print("dims",t); continue
        con=[]; decl=""; parts=[]
        for nm,w,_ in ins:
            if nm in("clk","aclk","clk_i","pclk"): con.append(f".{nm}(clk)")
            elif nm in("rst_n","aresetn"): con.append(f".{nm}(rst_n)")
            elif nm in("rst","rst_i","srst","reset"): con.append(f".{nm}(~rst_n)")
            else: pos=(pos*7+13)%(2048-w); con.append(f".{nm}(sh[{pos}+:{w}])")
        for nm,w,_ in outs: decl+=f" wire [{w-1}:0] u{k}_{nm};"; con.append(f".{nm}(u{k}_{nm})"); parts.append((f"u{k}_{nm}",w))
        top.append(decl); top.append(f" {t} u{k}({', '.join(con)});"); top.append(f" always_ff @(posedge clk) if (!rst_n) res[{k%64}] <= 0; else res[{k%64}] <= "+" ^ ".join(f"32'({a} >> {j})" for a,w in parts for j in range(0,w,32))+";"); k+=1
top.append(" always_ff @(posedge clk) o <= res[sel];\nendmodule")
open(out,"a").write("//T chip\n"+"\n".join(top)+"\n"); print(k,"instances")
