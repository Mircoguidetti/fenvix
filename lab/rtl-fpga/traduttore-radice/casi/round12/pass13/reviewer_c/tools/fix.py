"""tries the corrections of F1 and of the time of beginnings() on a copy: python3 -I fix.py FRONT"""
import sys
p=sys.argv[1]+"/netlist.py"; s=open(p).read()
a="other = Netlist(plain, self.given, None, False, False, True); mine = {n: v for v, n in self.names.items()}; begun = None\n        try: other.attempt(other.prepare); begun = set(other.begun)\n"
assert a in s
s=s.replace(a,"mine = {n: v for v, n in self.names.items()}; begun = other = None\n        try: other = Netlist(plain, self.given, None, False, False, True); other.attempt(other.prepare); begun = set(other.begun)\n")
a="        here = {}\n        for p in self.edge: here"
assert a in s
s=s.replace(a,"        if other is None: return [(place({'loc': x}), {v for p in self.edge if p.node.get('loc') == x for v in self.written(p.node)}) for x in gone]\n"+a)
open(p,"w").write(s)
