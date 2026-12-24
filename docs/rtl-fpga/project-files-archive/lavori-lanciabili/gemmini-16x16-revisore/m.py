import sys,time,json
from concurrent.futures import ProcessPoolExecutor
B='/tmp/rvx/lab/rtl-fpga/'
sys.path[:0]=[B+'idee-fable',B+'fase3/programmi',B+'fase2/compilatore']
import due_rocket, knockout as KO, compila, compila_v2
_G={}
def uno(a):
    n,k,v=a
    if n not in _G:_G[n]=KO.fnx.leggi_testo(open(f'/tmp/rvx/{n}.fnx').read())
    if v==1: r=due_rocket.misura(_G[n],k)
    else:
        t=time.time()
        try:
            d,p,i=compila_v2.compila(_G[n],k=k); r={'sta':True,'vcpl':i['vcpl'],'s':round(time.time()-t,1)}
        except (compila.ErroreCompila,compila.ErroreCalendario,compila.ErroreDividi) as e: r={'sta':False,'errore':f'{type(e).__name__}: {str(e)[:150]}','s':round(time.time()-t,1)}
    return n,k,v,r
if __name__=='__main__':
    n=sys.argv[1]; L=[(n,int(x.split('/')[0]),int(x.split('/')[1])) for x in sys.argv[2].split(',')]
    with ProcessPoolExecutor(4) as e:
        for r in e.map(uno,L): print(r,flush=True)
