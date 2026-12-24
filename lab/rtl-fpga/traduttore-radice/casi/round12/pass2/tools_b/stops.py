"""python3 -I stops.py GEN FROM TO WORDS : prints the circuits whose stop has these words"""
import sys,random,tempfile,importlib.util; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import jd,tree,netlist
gen,a,b,wd=sys.argv[1:5]; sp=importlib.util.spec_from_file_location("gen",f"/tmp/rev_g12p2_b/tools/{gen}.py"); g=importlib.util.module_from_spec(sp); sp.loader.exec_module(g)
for s in range(int(a),int(b)):
    top=f"c{s}"; text,ck=g.make(random.Random(s),top); f=f"/tmp/rev_g12p2_b/tmp/{top}.sv"; open(f,"w").write(text); d=tempfile.mkdtemp()
    try: tree.verilator([f],top,d); t=tree.load(d); netlist.translate(t,ck,lambda: tree.divisions([f],top))
    except tree.NoReference: pass
    except tree.Stop as e:
        if wd in str(e): print(s,e); print(text)
