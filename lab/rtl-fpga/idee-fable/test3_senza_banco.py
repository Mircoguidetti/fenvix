"""Test 3: knock-out di A ∩ B senza le 4 istanze ferme solo perché il banco di prova non le usa (porta AXI slave,
PLIC, error device, fbus_buffer). Variante con gli ingressi per l'host, carico A (N = 11.869, K = 1.186).
Uso: venv/bin/python -I test3_senza_banco.py A.fnx A.ist.json risultati/test3-knockout.json
"""
import json, sys
import os
Q = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, Q); sys.path.insert(0, os.path.join(Q, '..', 'fase2', 'compilatore'))
import knockout as KO, costo
A, MA, J = sys.argv[1:4]
r=json.load(open(J))
f=KO.fnx.leggi_testo(open(A).read()); m=json.load(open(MA))
togli={'ldut/fbus_coupler_from_port_named_slave_port_axi4','ldut/plic_domain','ldut/cbus/wrapped_error_device','ldut/fbus_buffer'}
S=set(r['AB']['spente_alte'])-togli
N, K = r['A']['N'], r['A']['K']
tr=KO.traccia(f,m,N,K)
cost,_=KO.costanti_di(f,m,S,tr); ing,bit=KO.ingressi_di(f,m,S)
g0,_=KO.knockout(f,m,set(),{}); g,_=KO.knockout(f,m,S,cost,ing)
c0,c1=costo.costi(g0)['totale'],costo.costi(g)['totale']
conf=KO.confronta(f,g,N,K)
assert conf[0] is None, conf
print('S',len(S),'legalizzate',c0,c1,f'{100*(1-c1/c0):.1f}%','bit',bit, 'confronto', conf)
a,b=KO.compila_misura(g0,(64,)),KO.compila_misura(g,(64,))
print('k64 utili',a[64]['utili'],b[64]['utili'],f"{100*(1-b[64]['utili']/a[64]['utili']):.1f}%",'vcpl',a[64]['vcpl'],b[64]['vcpl'])
