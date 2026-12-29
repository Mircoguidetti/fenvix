import os,sys; sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000); import mutate, proof
m,_,a=sys.argv[1].partition(":"); m!="none" and mutate.M[m](a)
o=proof.Proof.ask
def ask(self,m,rules,pairs,turn,*r):
    print("turn",turn,"rules",len(rules)); [print(" PAIR",n,str(x)[:300],"||",str(y)[:300]) for n,x,y in pairs]; return o(self,m,rules,pairs,turn,*r)
proof.Proof.ask=ask; ot=proof.Proof.tick
def tick(self,tree,folder,turn,k,active,way): print("tick",turn,k,active,way); return ot(self,tree,folder,turn,k,active,way)
proof.Proof.tick=tick; proof.main([sys.argv[2]+":"+os.path.basename(sys.argv[2])[:-3]])
