"""python3 -I fuzz3.py GEN N SEED [LABEL] : circuits of gen module GEN (function make(rng, name) -> text, clocks dict), judged on outputs only against THREE models of Verilator (serie, -O0, --public-flat-rw).
outcomes: same / due (some variant differs, translator has a NOTE) / NONOTE (some variant differs, no NOTE) / DIFF (all three differ from ours) / stop / noref / DIES / slow"""
import sys,os,time,json,random,re,glob,shutil,tempfile,signal,subprocess,resource,traceback,collections,importlib.util
sys.path.insert(0,"/tmp/rev_g12p2_b/tools")
import jd, tree, netlist
W=jd.W
VAR={"serie":[],"O0":["-O0"],"O3":["-O3"],"pub":["--public-flat-rw"]}
class P3(jd.Part):
    def __init__(s,k,files,top,opts,folder,clocks):
        s.k=k; p=f"Vt{k}"
        r=subprocess.run([jd.VER,"--cc","--no-timing",*jd.LINT,*opts,"--top-module",top,"--prefix",p,"-Mdir",folder,*files],capture_output=True,text=True,errors="replace")
        if r.returncode: raise jd.NoRef("verilator: "+next((l for l in r.stderr.split("\n") if "%Error" in l),r.stderr[-200:])[:200])
        s.ports=jd.ports_of(folder,p); s.clocks=clocks; s.clk=list(clocks); s.ins=[q for q in s.ports if q[0]=="IN" and q[1] not in clocks]; s.outs=[q for q in s.ports if q[0]=="OUT"]; s.folder=folder
        s.text="#undef VL_PCH_INCLUDED\n"+"\n".join(f'#include "{x}"' for x in sorted(glob.glob(f"{folder}/{p}*.cpp")))+f"""
static void run{k}(FILE* in, FILE* out) {{ VerilatedContext* ctx = new VerilatedContext; ctx->fatalOnError(false); ctx->threads(1); {p}* t = new {p}(ctx); uint8_t op;
  while (fread(&op, 1, 1, in) == 1) {{ if (op == 0) {{ {" ".join(f"I(in, t->{n});" for n in s.clk)} }} if (op == 1) {{ {" ".join(f"I(in, t->{q[1]});" for q in s.ins)} }} if (op == 2) t->eval(); if (op == 3) {{ {" ".join(f"O(out, t->{q[1]});" for q in s.outs)} }} }} }}
"""
class Late(Exception): pass
def ring(*_): raise Late()
def group(jobs,ticks,seeds,limit=20):
    d=tempfile.mkdtemp(prefix="b3_"); out={}; parts=[]
    try:
        for k,(f,top,ck) in enumerate(jobs):
            t0=time.time()
            try:
                signal.alarm(limit)
                os.mkdir(f"{d}/t{k}"); tree.verilator([f],top,f"{d}/t{k}"); t=tree.load(f"{d}/t{k}")
                fnx,net=netlist.translate(t,ck,lambda: tree.divisions([f],top))
                tt=time.time()-t0; notes=net.notes(); signal.alarm(0)
                jd.DIRS.clear(); jd.DIRS.update({n:"IN" for n in net.inputs.values()}); jd.DIRS.update({n:"OUT" for n in net.outputs.values()})
                F=jd.Fnx(fnx); ps=[]
                for j,(v,o) in enumerate(VAR.items()):
                    os.mkdir(f"{d}/m{k}_{j}"); ps.append((v,P3(k*10+j,[f],top,o,f"{d}/m{k}_{j}",{n:c for n,c in ck.items() if n in fnx.clocks})))
                parts.append((k,F,ps,notes,round(tt,1),net))
            except Late: out[k]=("slow",f"translation over {limit}s")
            except tree.Stop as e: out[k]=("stop",str(e))
            except (tree.NoReference,jd.NoRef) as e: out[k]=("noref",str(e))
            except Exception as e: out[k]=("DIES",repr(e)[:200]+" "+" < ".join(f"{os.path.basename(x.filename)}:{x.lineno}" for x in reversed(traceback.extract_tb(e.__traceback__)[-4:])))
            finally: signal.alarm(0)
        if not parts: return out
        inc,rt=jd.runtime(); io=jd.HARN[jd.HARN.index("#include <type_traits>"):jd.HARN.index("int main")]
        al=[p for x in parts for _,p in x[2]]
        open(d+"/all.cpp","w").write(io+"".join(p.text for p in al)+"int main(int c, char** a) { FILE* in = fopen(a[1], \"rb\"); FILE* out = fopen(a[2], \"wb\"); int k = atoi(a[3]); "+" ".join(f"if (k == {p.k}) run{p.k}(in, out);" for p in al)+" fclose(out); _exit(0); }\n")
        r=subprocess.run([*jd.CXX,"-include",rt+"/h.h",*(f"-I{p.folder}" for p in al),*inc,d+"/all.cpp",*glob.glob(rt+"/*.o"),"-pthread","-o",d+"/all"],capture_output=True,text=True)
        if r.returncode:
            if len(jobs)>1: return None
            out[0]=("noref","c++ "+next((l for l in r.stderr.split("\n") if "error" in l),"")[:200]); return out
        for k,F,ps,notes,tt,net in parts:
            bad={}; mv=0; names=set()
            try:
                for v,p in ps:
                    sh=f"{p.folder}/sim"; open(sh,"w").write(f'#!/bin/sh\nexec {d}/all "$1" "$2" {p.k}\n'); os.chmod(sh,0o755); p.exe=sh
                    for q,seed in enumerate(seeds):
                        df,m,_,_=jd.drive(F,p,seed,ticks,jd.consts_of([jobs[k][0]]),jd.MODES[q%3]); mv=max(mv,m)
                        if df: names|=set(df); n,(a,x,y)=next(iter(df.items())); bad[v]=f"seed {seed} {n} tick {a}: ours {x:#x} {v} {y:#x}"; break
                kind="same" if not bad else "DIFF" if len(bad)==4 else "NONOTE" if not notes else "due" if net.explained(names) else "BADNOTE"
                out[k]=(kind,f"moved {mv} regs {len(F.R)} mem {len(F.M)} t {tt} {bad if bad else ''} notes {len(notes)} {' || '.join(notes)[:400] if bad else ''}")
            except jd.NoRef as e: out[k]=("noref",str(e))
            except Exception as e: out[k]=("DIES","judge "+repr(e)[:200])
        return out
    finally: shutil.rmtree(d,ignore_errors=True)
def safe(jobs,ticks,seeds,limit):
    rd,wr=os.pipe(); c=os.fork()
    if not c:
        try:
            os.setsid(); os.close(rd); resource.setrlimit(resource.RLIMIT_AS,(4<<30,4<<30)); signal.signal(signal.SIGALRM,ring)
            try: r=group(jobs,ticks,seeds)
            except BaseException as e: r=None if len(jobs)>1 else {0:("DIES",repr(e)[:200])}
            with os.fdopen(wr,"w") as h: json.dump(r,h)
        finally: os._exit(0)
    os.close(wr); import select; buf=b""; end=time.time()+limit; late=False
    while True:
        if not select.select([rd],[],[],max(0,end-time.time()))[0]: late=True; os.killpg(c,signal.SIGKILL); break
        x=os.read(rd,65536)
        if not x: break
        buf+=x
    os.close(rd); os.waitpid(c,0)
    r=None if late or not buf else json.loads(buf)
    if r is not None and len(r)==len(jobs): return [tuple(r[str(k)]) for k in range(len(jobs))]
    if len(jobs)==1: return [("slow","")] if late else [("DIES","process")]
    return [y for j in jobs for y in safe([j],ticks,seeds,90)]
if __name__=="__main__":
    gen,N,seed=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); budget=float(sys.argv[4]) if len(sys.argv)>4 else 500; t0=time.time()
    sp=importlib.util.spec_from_file_location("gen",f"{W}/tools/{gen}.py"); g=importlib.util.module_from_spec(sp); sp.loader.exec_module(g)
    folder=f"{W}/rnd/{gen}"; os.makedirs(folder,exist_ok=True); tot=collections.Counter(); why=collections.Counter(); B=8
    for a in range(0,N,B):
        if time.time()-t0>budget: break
        jobs=[]
        for s in range(seed+a,seed+min(a+B,N)):
            top=f"c{s}"; text,ck=g.make(random.Random(s),top); f=f"{folder}/{top}.sv"; open(f,"w").write("//clk "+top+" "+(",".join(f"{n}={p}@{q}" for n,(p,q) in ck.items()) or "-")+"\n"+text); jobs.append((f,top,ck))
        for (f,top,_),(k,x) in zip(jobs,safe(jobs,200,(1,2,3),150)):
            tot[k]+=1
            if k=="same": tot["same_with_note"]+="notes 0" not in x; os.remove(f)
            elif k in("stop","noref"): why[k+" "+re.sub(r"\d+|[\w.$]*\.[\w.$]+|^\w+:","#",x)[:110]]+=1; os.remove(f) if k=="stop" or tot[k]>5 else None
            else: print(k,top,x,flush=True)
    print("TOTAL",gen,seed,dict(tot),f"{time.time()-t0:.0f}s"); [print("   ",n,w) for w,n in why.most_common(14)]
