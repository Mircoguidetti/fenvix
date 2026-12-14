# Revisore S giro 3 (revisione-S-giro3.md, rilievo G3-M2): cosa succede se il rallentamento ammesso e' fisso in valore assoluto (quello di D=25)
# Uso: python3 -I R8_budget_fisso.py. Cosa si conta: GB vendibili in piu (pool, oltre i livelli) e (A) livelli, 100 server x 512 GB,
# se il rallentamento ammesso e' quello ASSOLUTO del caso D=25 (non "30% piu freddo" per ogni D). Stesso modello di S3_pareggio_D.
# invece che "30% piu' freddo su NVMe" per ogni D. a=1, S_n=18,2. Metodo A: formula chiusa + bisezione.
import math
SN=18.2; T=lambda y: -math.log(y)
def f_max(bud, ln, lp, c):
    def costo(f):
        cp=min(c,f); return lp*(T(1-f)-T(1-f+cp))+ln*T(1-f+cp)
    lo,hi=0.0,1-1e-12
    for _ in range(200):
        m=(lo+hi)/2
        if costo(m)<=bud: lo=m
        else: hi=m
    return lo
B=(SN+25)*T(0.7)
for nome,p,s0 in [("VPS",0.90,0.016),("Azure 8%",0.49,0.08),("core dedicati",0.29,0.18)]:
    for D in (6,25,80,120):
        ln=SN+D; K2=1-math.exp(-B/ln)   # quota NVMe sola con lo stesso rallentamento assoluto
        A=p*100*512*K2/(1-K2)
        for X in (4.3,10.9):
            f=f_max(B,ln,SN+X,s0/p); g=max(0.0,p*100*512*(f-K2)) if SN+X<ln else 0.0
            print(f"{nome:14s} D={D:4} K'={K2:6.1%} (A)={A:7.0f}  X={X:5}: pool +{g:6.0f} GB ({g/A:6.1%} di A)")
