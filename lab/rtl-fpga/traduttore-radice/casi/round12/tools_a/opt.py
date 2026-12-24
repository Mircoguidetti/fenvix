import sys; sys.path.insert(0,'/tmp/rev_g12_a/tools'); import jd
jd.VARIANTS={"serie":[],**{o:[o] for o in ("-fno-dfg","-fno-dfg-synthesize","-fno-dfg-peephole","-fno-const-bit-op-tree","-fno-gate","-fno-expand","-fno-inline","-fno-const","-fno-life","-fno-dfg-synthesize-all")}}
print(*jd.apart(200,[sys.argv[1]],sys.argv[2],jd.parse_clocks(sys.argv[3]),100))
