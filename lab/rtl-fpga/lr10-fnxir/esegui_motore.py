"""lr10-fnxir: il programma compilato per 8 FPGA fa le stesse cose del chip? Compila un FNX-IR piccolo (il 3x3 di lr10) con
compila_fpga.py della fase 2 (la stessa strada delle 8 parti di lr10: anticipa, dividi, legalizza, bilancia, compila), lo
scrive su file, lo rilegge e lo esegue nel modello C++ del motore (fase2/modello/veloce.py, che si ferma a ogni regola
dell'ISA). A ogni ciclo uscite, registri e memorie si confrontano con l'interprete della fase 1 sul FNX-IR di partenza.
Ingressi a caso (seme fisso). --stato-a-caso: ogni registro parte da un valore a caso (messo nel FNX-IR come valore
iniziale; le memorie partono da 0) e il reset resta spento: si muove tutto il chip. Senza: reset alto per 12 cicli.
Uso: venv/python -I esegui_motore.py FNX K [--cicli 100] [--seme 1] [--stato-a-caso] [--guasto]
--guasto: dopo 5 cicli cambia un registro nell'interprete: il confronto si deve fermare.
"""
import argparse
import os
import random
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(F2, x) for x in ('compilatore', 'motore', 'modello')] + [os.path.join(QUI, '..', 'fase1', 'fnxir')]
os.environ.setdefault('FNXM_CARTELLA', os.path.join(tempfile.gettempdir(), 'lr', 'motore'))   # non scrive in fase2/
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402

p = argparse.ArgumentParser()
p.add_argument('fnx')
p.add_argument('k', type=int)
p.add_argument('--cicli', type=int, default=100)
p.add_argument('--seme', type=int, default=1)
p.add_argument('--stato-a-caso', action='store_true')
p.add_argument('--guasto', action='store_true')
a = p.parse_args()
r, t = random.Random(a.seme), time.time()
f = fnx.leggi_testo(open(a.fnx).read())
if a.stato_a_caso:
    for d in f.regs.values():
        if not d['interno']:
            d['init'] = r.getrandbits(d['larghezza'])
tab = ISA.leggi_tabella()
doc, prog, info = compila_fpga.compila_fpga(f, 8, k=a.k, tab=tab, sposta=False)
print(f"compilato: 8 FPGA, k {a.k}, vcpl {info['vcpl']} (per FPGA {info['vcpl_fpga']}), parole scambiate "
      f"{info['parole_scambiate']}, {time.time() - t:.0f} s", flush=True)
with tempfile.TemporaryDirectory() as d:
    nome = os.path.join(d, 'chip')
    modello_rif.scrivi_file(nome, doc, prog, tab)
    del doc, prog
    m = veloce.Macchina(modello_rif.Programma.da_file(nome, tab))
rif, t, confronti, cambiati, prima = interprete.Interprete(f), time.time(), 0, set(), None
for c in range(a.cicli):
    val = {n: r.getrandbits(w) if n != 'reset' else int(c < 12 and not a.stato_a_caso) for _i, n, w in f.ingressi}
    if a.guasto and c == 5:
        i = next(i for i, d in f.regs.items() if d['nome'].endswith('_pc') or not d['interno'])
        rif.R[i] ^= 1
    rif.imposta(val)
    atteso = rif.valuta()
    rif.fronte()
    m.scrivi_ingressi(val)
    s = m.vcycle()
    stato = rif.stato()
    diversi = [('uscita', n) for n, v in atteso.items() if s['uscite'][n] != v]
    diversi += [('stato', n) for n, v in stato.items() if (s['registri'][n] if n in s['registri'] else s['memorie'][n]) != v]
    confronti += len(atteso) + len(stato)
    if diversi:
        sys.exit(f'ciclo {c}: DIVERSI {len(diversi)}: {diversi[:5]}')
    if prima is not None:
        cambiati |= {n for n, v in stato.items() if prima[n] != v}
    prima = {n: list(v) if isinstance(v, list) else v for n, v in stato.items()}
print(f"{a.cicli} cicli, seme {a.seme}, {'stato a caso' if a.stato_a_caso else 'da zero con reset'}: {confronti} confronti, 0 diversi; "
      f"registri e memorie che cambiano almeno una volta {len(cambiati)} su {len(prima)}; {time.time() - t:.0f} s")
