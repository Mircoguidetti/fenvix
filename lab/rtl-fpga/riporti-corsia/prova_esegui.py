"""`conta_riporti.esegui` (un ciclo del chip dal programma legalizzato) contro l'interprete di riferimento della fase 1 (`fnxir/interprete.py`), senza
riporti rotti: stato nuovo e uscite uguali, su stati, ingressi e memorie a caso. Uso: venv-o8/python -I prova_esegui.py CHIP.fnx:CICLI ..."""
import os
import random
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conta_riporti as C  # noqa: E402  (mette nel percorso i moduli delle fasi 1 e 2)
import catene_mux  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import lut  # noqa: E402


def parole(v, xs):
    return sum(v[x] << 16 * j for j, x in enumerate(xs))


male = 0
for x in sys.argv[1:]:
    chip, cicli = x.rsplit(':', 1)
    with open(chip) as h:
        f = catene_mux.catene_mux(fnx.leggi_testo(h.read()))[0]
    W = lut.fondi(compila_fpga.prepara(f, catene=False))[0]
    rif, diversi, scritte = interprete.Interprete(f), 0, 0
    for s in range(int(cicli)):
        rnd = random.Random(s)                    # gli stessi valori, nello stesso ordine, di `esegui`
        for gruppo, dove in ((W.stato, rif.R), (W.ingressi, rif.I)):
            for i, d in sorted(gruppo.items(), key=lambda q: str(q[0])):
                dove[i] = sum(rnd.getrandbits(min(16, d['w'] - 16 * j)) << 16 * j for j in range(len(d['parole'])))
        for m, d in W.memorie.items():
            rif.M[m] = [sum(random.Random(f"{s} {(m, a * d['n'] + j)}").getrandbits(min(16, d['w'] - 16 * j)) << 16 * j for j in range(d['n'])) for a in range(d['P'])]
        uscite = rif.valuta()
        (stato, usc, lst), _p = C.esegui(W, s)
        rif.fronte()
        scritte += len(lst)
        diversi += sum(parole(stato, d['parole']) != rif.R[i] for i, d in W.stato.items()) + sum(parole(usc, xs) != uscite[n] for n, _w, xs in W.uscite)
    print(f'{chip}: {cicli} cicli, {len(W.stato)} registri, {len(W.uscite)} uscite, {scritte} scritture in memoria, valori diversi {diversi}')
    male += diversi
raise SystemExit(bool(male))
