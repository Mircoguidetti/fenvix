import sys; sys.path.insert(0, sys.argv[1])
import netlist
o = netlist.Netlist.remarks
def r(self):
    print([(k, m, sorted(map(str, n))) for k, (m, n) in self.tree.doubts().items()], sorted(self.names.values())); netlist.Netlist.remarks = o; return o(self)
netlist.Netlist.remarks = r
import check; sys.argv = ["check.py", *sys.argv[2:]]
import runpy; runpy.run_path(sys.argv[0] if False else netlist.__file__.replace("netlist.py", "check.py"), run_name="__main__")
