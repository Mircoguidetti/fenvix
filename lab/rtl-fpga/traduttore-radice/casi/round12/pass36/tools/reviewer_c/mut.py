"""mut.py SEED COUNT FILES...: one change in the source, the judge on the right one with the translation of the wrong one. Prints what is called `same`"""
import sys,os,re,random,time,tempfile
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import check,netlist,tree
real=netlist.translate
R=[(r"if \(!clk\)","if (clk)"),(r"posedge (c\w*)\)",r"negedge \1)"),(r" or negedge \w+",""),(r"<= (\w+)\[",r"<= ~\1["),(r" \+ 1\b"," + 2"),(r" < "," <= "),(r" > "," >= "),(r" >= "," > "),(r"\bsigned ",""),(r"'0;","'1;"),(r"<= 0;","<= 1;"),(r" & "," | "),(r" && "," || "),(r" \^ "," | "),(r" - "," + "),(r"==","!="),(r">>>",">>"),(r"\$signed\(","("),(r"if \((\w+)\)",r"if (!\1)"),(r"\? (\w+) : (\w+)",r"? \2 : \1"),(r"<<",">>"),(r"else if","if")]
r=random.Random(int(sys.argv[1])); files=sys.argv[3:]
def job(f,g,k):
    d=tempfile.mkdtemp(prefix="wrong_")
    try: tree.verilator([g],"t",d); tw=tree.load(d,([g],"t",()))
    except tree.NoReference: return "no reference",""
    netlist.translate=lambda t,given,div,*a,**kw: real(tw,given,lambda: tree.divisions([g],"t",()),*a,**kw)
    return check.judge([f],"t")
for n in range(int(sys.argv[2])):
    f=r.choice(files); s=open(f).read(); found=[(m,p,q) for p,q in R for m in re.finditer(p,s)]
    if not found: continue
    m,p,q=r.choice(found); w=s[:m.start()]+re.sub(p,q,m[0])+s[m.end():]; g=f"/tmp/rev_g36_c/c/mut_{sys.argv[1]}_{n}.sv"; open(g,"w").write(w); pid=os.fork()
    if not pid:
        try:
            a=time.time(); o,d=job(f,g,n)
            if o not in ("different","no reference"): print(n,os.path.basename(f),repr(m[0]),"->",repr(re.sub(p,q,m[0])),"@",m.start(),o,d[:230],flush=True)
            else: print(n,o,flush=True)
        except Exception as e: print(n,os.path.basename(f),"EXC",repr(e)[:150],flush=True)
        finally: os._exit(0)
    os.waitpid(pid,0)
