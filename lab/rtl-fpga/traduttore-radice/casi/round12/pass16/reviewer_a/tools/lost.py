import sys,os,tempfile
sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000)
import tree,netlist,check
f,top=sys.argv[1:3]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); t.doubts(); p=t.plain
g=lambda t:sorted(tree.place(x) for x in t.at.values() if x["type"]=="DIVS")
print("normal",g(t)); print("O0",p and g(p))
