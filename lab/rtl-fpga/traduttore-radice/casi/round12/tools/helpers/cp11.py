import glob,os,re,shutil
out=[]
S={"a":"/tmp/rev_g12p11_a/findings","b":"/tmp/rev_g12p11_b/findings","c":"/tmp/rev_g12p11_c/findings"}
for k,d in S.items():
    for f in sorted(glob.glob(d+"/**/*.sv",recursive=True)):
        rel=os.path.relpath(f,d)
        if os.path.getsize(f)>40000: print("big",rel); continue
        if rel.startswith("perf/") and re.search(r"32|64|4000|2000|1000|600|arrmul\.|arrmul24|dadda\.|m1\.|crc512|ldpc|bitonic",rel): print("skip",rel); continue
        if k=="c" and rel.split("/")[0] in("big",): print("skip",rel); continue
        t=open(f).read(); ms=re.findall(r"^\s*module\s+(?:automatic\s+)?(\w+)",t,re.M); b=os.path.basename(f)[:-3]
        top=b if b in ms else "t" if "t" in ms else ms[-1] if ms else None
        if not top: print("notop",rel); continue
        g="reviewer_"+k+"/"+rel; os.makedirs(os.path.dirname(g),exist_ok=True); shutil.copy(f,g)
        c=re.search(r"//C clk=(\d+)",t); out.append(f"round12/pass11/{g}\t{top}\t"+(f"clk={c[1]}" if c else "")+"\t\t\tsame")
open("/tmp/n/p11.tsv","w").write("\n".join(out)+"\n"); print(len(out))
