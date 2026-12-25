"""line/statement delta debugging: red2.py FILE OUT 'text of the exception'"""
import sys,os,re,tempfile,time,shutil
sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import check,netlist,tree
def bad(t):
    d=tempfile.mkdtemp(); f=d+"/t.sv"; open(f,"w").write(t); os.mkdir(d+"/v")
    try:
        tree.verilator([f],"t",d+"/v"); T=tree.load(d+"/v",([f],"t",())); net=netlist.translate(T,check.periods(netlist.clocks_of(T)[0])[0],None,False,True)[1]
    except Exception: shutil.rmtree(d); return False
    try: net.notes(); return False
    except tree.Stop: return True
    except Exception: return False
    finally: shutil.rmtree(d)
src=open(sys.argv[1]).read(); src=re.sub(r"^//.*\n","",src); start=time.time(); assert bad(src)
def toks(t): return re.findall(r"\bbegin\b|\bend\b|;|[^;]+?(?=;|\bbegin\b|\bend\b)|[^;]+$",t,re.S)
go=True
while go and time.time()-start<float(sys.argv[3]):
    go=False; T=toks(src)
    for n in (24,12,6,4,3,2,1):
        i=0
        while i+n<=len(T) and time.time()-start<float(sys.argv[3]):
            u=T[:i]+T[i+n:]; s="".join(u)
            if s!=src and bad(s): T=u; src=s; go=True
            else: i+=1
    open(sys.argv[2],"w").write(src)
print(src)
