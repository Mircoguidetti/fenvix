import os
def patch(bench):
    o=bench.Reference.__init__
    def init(self,folder,net,*r):
        o(self,folder,net,*r); print('   model: state',[net.names[v] for v in self.state],'missing',self.missing,'hidden',getattr(self,'hidden',None))
    bench.Reference.__init__=init
