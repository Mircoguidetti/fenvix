# MISURA: due FNX-IR eseguiti nell'interprete della fase 1 con gli stessi ingressi (reset per 20 cicli), uscite e stato confrontati a ogni ciclo.
# Uso (da fase1/fnxir/): python3 ../../fase2/analisi/uguali_fnx.py a.fnx b.fnx cicli
import sys
sys.path.insert(0,'.'); import fnx, interprete
a=interprete.Interprete(fnx.leggi_testo(open(sys.argv[1]).read()))
b=interprete.Interprete(fnx.leggi_testo(open(sys.argv[2]).read()))
fa=fnx.leggi_testo(open(sys.argv[1]).read())
n=int(sys.argv[3])
for c in range(n):
    val={nome:(1 if c<20 else 0) for _i,nome,w in fa.ingressi}
    a.imposta(val); b.imposta(val)
    oa=a.valuta(); ob=b.valuta()
    a.fronte(); b.fronte()
    sa,sb=a.stato(),b.stato()
    if oa!=ob or sa!=sb:
        print('DIVERSI al ciclo',c); sys.exit(1)
print(n,'cicli uguali (uscite e stato)')
