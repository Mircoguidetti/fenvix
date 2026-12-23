"""I riporti spezzati cambiano davvero un risultato? `conta_riporti.danno` usa stati a caso tutti uguali come forma e può non arrivare mai nel punto
giusto. Qui ogni parola di stato, ingresso e memoria è a caso con forma a caso (tutti 0, tutti 1, pochi 1, tanti 1, metà): si cercano cicli del chip in cui
lo stato nuovo, le uscite o le scritture in memoria sono diversi. Uno solo basta a dire "il programma sbaglia"; nessuno non dice "innocuo".
Uso: venv-o8/python -I trova_danno.py risultati/CORSA.json CICLI      (una riga per ogni insieme diverso di riporti spezzati)"""
import json
import os
import random
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conta_riporti as C  # noqa: E402
import catene_mux  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import lut  # noqa: E402


class Forme(random.Random):
    """getrandbits con una forma a caso per parola"""

    def getrandbits(self, n):
        f = int(self.random() * 5)
        x = [super(Forme, self).getrandbits(n) for _ in range(3)]
        return [0, (1 << n) - 1, x[0] & x[1] & x[2], x[0] | x[1] | x[2], x[0]][f]


C.random.Random = Forme
with open(sys.argv[1]) as h:
    corsa = json.load(h)
chip = C.corse()[corsa['corsa'].split('-')[0]][0]
with open(chip) as h:
    W = lut.fondi(compila_fpga.prepara(catene_mux.catene_mux(fnx.leggi_testo(h.read()))[0], catene=False))[0]
nomi = {x: i for i, s in W.stato.items() for x in s['parole']}
visti = {}
for n in corsa['calendari']:
    if n['rotti']:
        visti.setdefault(tuple(tuple(r) for r in n['rotti']), []).append(n['colonna'])
for rotti, colonne in visti.items():
    assert all(W.istr[a]['nome'] == na and W.istr[b]['nome'] == nb for a, na, _ca, b, nb, _cb in rotti), 'non è lo stesso programma'
    legami, persi, male, primo, registri = [(r[0], r[3]) for r in rotti], 0, 0, None, set()
    for s in range(int(sys.argv[2])):
        (g, _p), (r, p) = C.esegui(W, s), C.esegui(W, s, legami)
        persi += p > 0
        if g != r:
            male += 1
            primo = s if primo is None else primo
            registri |= {nomi[x] for x in g[0] if g[0][x] != r[0][x]}
    print(f"{corsa['corsa']}\t{', '.join(colonne)}\tspezzati {len(rotti)}\tcicli {sys.argv[2]}\tcon un riporto perso {persi}\tcon il risultato sbagliato {male}"
          f"\tprimo {primo}\tregistri sbagliati {len(registri)}", flush=True)
