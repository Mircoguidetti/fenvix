p="/tmp/rev_g15_c/fix/lab/rtl-fpga/traduttore-radice/front/netlist.py"; s=open(p).read()
def r(a,b):
    global s
    assert s.count(a)==1,(a,s.count(a)); s=s.replace(a,b)
r("                if v in self.by_variable:\n                    if v in inside or op","                if v in self.by_variable:\n                    if chosen.get('hold') and not s.dims and (x := last[chosen['hold']](v, 0)): return x >> low & (1 << w) - 1\n                    if v in inside or op")
r("itself = key[0] in self.latches or any(","itself = key[0] in self.latches or any("); r("still[key] = 0 if itself else None; more","still[key] = 0 if itself and not begun(key[0]) else None; more")
r("                if not itself: still[key] = fixed(x)\n","                if not itself and not begun(key[0]): still[key] = fixed(x)\n")
r("        def known(node, all_of_them):","        begun = lambda v: self.declared.get(v) or self.init.get(v)   # noqa: E731\n\n        def known(node, all_of_them):")
r("            names.clear(); through.clear(); found = {value(s.node, {None: 0})}","            names.clear(); through.clear(); found = {value(s.node, {None: 0})} | {value(s.node, {None: k, 'hold': k}) for k in (1, 2)}")
open(p,"w").write(s)
