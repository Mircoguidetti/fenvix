import sys
sys.path.insert(0,''+__import__('os').environ.get('RR','/tmp/rev_g10_a/repo')+'/lab/rtl-fpga/traduttore-radice/front')
import check,netlist,tree,tempfile,shutil
import abbassa
f,top,clk=sys.argv[1:4]
d=tempfile.mkdtemp()
tree.verilator([f],top,d); t=tree.load(d)
c=check.clocks(clk) if clk!='-' else check.periods(netlist.clocks_of(t)[0])[0]
fn,n=netlist.translate(t,c,lambda:tree.divisions([f],top))
print(fn.testo() if fn.regs or fn.mems else (fn.nodi,fn.uscite))
if 'low' in sys.argv: print(abbassa.abbassa(fn)[0].testo())
shutil.rmtree(d)
