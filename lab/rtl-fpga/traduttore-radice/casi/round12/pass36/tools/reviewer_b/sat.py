import os,sys; sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000); import proof
o=proof.Proof.ask
def ask(self,m,rules,*r):
    for j in range(len(rules)+1):
        s=proof.timed_solver(m); [s.assert_formula(x) for x in (rules if j==len(rules) else [rules[j]])]; q=s.check_sat(); print(j,q,"" if j==len(rules) else str(rules[j])[:200]) if str(q)!="sat" or j==len(rules) else 0
    return o(self,m,rules,*r)
proof.Proof.ask=ask; f=sys.argv[1]; proof.main([f+":"+os.path.basename(f)[:-3]])
