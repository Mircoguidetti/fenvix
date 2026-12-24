"""python3 -I sn.py GEN FROM N : circuits equal in all the models but with a note: the kinds of notes and one seed for each"""
import sys,random,tempfile,importlib.util,re,collections,shutil; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import jd,tree,netlist
gen,a,n=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); sp=importlib.util.spec_from_file_location("gen",f"/tmp/rev_g12p2_b/tools/{gen}.py"); g=importlib.util.module_from_spec(sp); sp.loader.exec_module(g); c=collections.defaultdict(list)
for s in range(a,a+n):
    top=f"c{s}"; text,ck=g.make(random.Random(s),top); f=f"/tmp/rev_g12p2_b/tmp/{top}.sv"; open(f,"w").write(text); d=tempfile.mkdtemp()
    try:
        tree.verilator([f],top,d); t=tree.load(d); _,x=netlist.translate(t,ck,lambda: tree.divisions([f],top))
        for z in x.notes(): c[re.sub(r"line \d+|c\d+[\w.]*|\d+","#",z)[:90]].append(s)
    except (tree.NoReference,tree.Stop): pass
    shutil.rmtree(d)
for k,v in c.items(): print(len(v),k,v[:6])
