import sys
FILE=sys.argv[1] if len(sys.argv)>1 else 'lavori.txt'
def carica(cor):
    t={}
    for r in open(FILE):
        if r.startswith('#') or not r.strip(): continue
        n,g,d=r.split()[:3]
        d=[x for x in d.replace('@CORSIA@',cor).split(',') if x!='-']
        t[n]=(float(g),d)
    return t
def fine(t,ritardo={}):
    f={}
    def F(n):
        if n not in f:
            g,d=t[n]; f[n]=max([ritardo.get(n,0)]+[F(x) for x in d])+g
        return f[n]
    return max(F(n) for n in t),f
for nome,cor in (('corsia con il suo circuito','C7'),('corsia: Mirco dice no dopo la prova gratis','SI'),('sintesi di lr10 senza aspettare la corsia','CMP1')):
    t=carica(cor); tot,f=fine(t)
    print(f'{nome}: fine al giorno {tot:g}; sintesi di lr10 al giorno {f["LR10"]:g}')
    for n in ('C1','C3','CMP2','RT1','PCIM','URAM','SV4'):
        inizio=f[n]-t[n][0]; x=inizio
        while fine(t,{n:x+.01})[0]<=tot+1e-9: x+=.01
        print(f'  {n}: puo partire al giorno {inizio:g}, margine {x-inizio:.1f} giorni')
