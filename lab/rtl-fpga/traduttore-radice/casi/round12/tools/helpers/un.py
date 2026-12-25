# which names are not explained: FILE...
import sys,os; os.environ.setdefault("FRONT_PLAIN","all"); sys.path.insert(0,"."); sys.setrecursionlimit(20000); import check,netlist
old=netlist.Netlist.explained
def ex(self,names,model=None):
    r=old(self,names,model)
    if not r: print("   NOT", model, [n for n in names if not old(self,[n],model)][:8], [ (x[0][:60],x[2]) for x in self.remarks()][:0])
    return r
netlist.Netlist.explained=ex
for f in sys.argv[1:]:
    t=os.path.basename(f)[:-3]; print(t, check.judge([os.path.abspath(f)],t)[0],flush=True)
