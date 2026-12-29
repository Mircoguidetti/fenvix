import os,sys; sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import proof
o=proof.Proof.__init__
def i(self,net,*a): o(self,net,*a); print(self.differ,self.open,[(t,{(net.names.get(k[0],k[0]) if isinstance(k,tuple) else k, k[1] if isinstance(k,tuple) else ""):v for k,v in s.items()}) for t,s in self.scenes])
proof.Proof.__init__=i
for f in sys.argv[1:]: proof.main([f+":"+os.path.basename(f)[:-3]])
