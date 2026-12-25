import sys; sys.path.insert(0,'.'); import fuzz
for s in sys.argv[2:]:
    k,n,t=fuzz.circuit(int(s),sys.argv[1]); open(f'/tmp/n/d/{n}.sv','w').write(t)
