"""Il programma con O8 è giusto? Il modello C++ della fase 2 corre i programmi scritti da `misura.py --programmi` e, a ogni
ciclo, lo sha256 dello stato per nome (uscite, registri, memorie) deve essere quello dell'interprete della fase 1 sul
FNX-IR (come `fase2/modello/prova_rocket_cpp.py`, con l'interprete corso una volta sola per tutti i programmi).
Con F > 1 l'interprete corre il FNX-IR con le letture anticipate (`anticipato.fnx`), e a ogni ciclo anche quello originale:
stesso stato sui nomi originali.
Con --guasto, nel primo programma le `LST` del core che ne ha di più diventano `NOP #1` (stessi tempi, memorie mai
scritte): il confronto deve accorgersene, e allora l'uscita è 0.
Uso: venv-o8/python -I modello.py CHIP.fnx --anticipato FILE.fnx --cicli 300 PROGRAMMA [PROGRAMMA ...]
"""
import argparse
import hashlib
import json
import os
import struct
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
FASE2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(FASE2, 'modello'), os.path.join(FASE2, 'compilatore'), os.path.join(FASE2, 'motore'),
                os.path.join(QUI, '..', 'fase1', 'fnxir'), os.path.join(QUI, '..', 'fase1')]
import esporta  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import prova_rocket_cpp  # noqa: E402
import veloce  # noqa: E402


def rompi(nome, dove, tab):
    """copia del programma con le `LST` di un core diventate `NOP #1`"""
    with open(nome + '.fnxp.json') as f:
        doc = json.load(f)
    with open(nome + '.fnxp.bin', 'rb') as f:
        dati = f.read()
    parole = list(struct.unpack(f'<{len(dati) // 8}Q', dati))
    lst = {}
    for v in doc['core']:
        pos = range(v['inizio'], v['inizio'] + v['lunghezza'])
        lst[(v['fpga'], v['core'])] = [i for i in pos if ISA.decodifica(tab, parole[i])[0] == 'LST']
    chi = max(sorted(lst), key=lambda c: len(lst[c]))
    for i in lst[chi]:
        parole[i] = ISA.codifica(tab, 'NOP', n=1)
    dati = struct.pack(f'<{len(parole)}Q', *parole)
    doc['bin_sha256'] = hashlib.sha256(dati).hexdigest()
    with open(dove + '.fnxp.json', 'w') as f:
        json.dump(doc, f)
    with open(dove + '.fnxp.bin', 'wb') as f:
        f.write(dati)
    print(f'guasto: {len(lst[chi])} LST tolte dal core {chi}', flush=True)
    return dove


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('programmi', nargs='+')
    a.add_argument('--anticipato')
    a.add_argument('--cicli', type=int, default=300)
    a.add_argument('--guasto', action='store_true')
    o = a.parse_args()
    tab = ISA.leggi_tabella()
    meta = o.cicli // 2
    reset = lambda c: 1 if c < 20 or meta <= c < meta + 20 else 0   # noqa: E731  (come prova_rocket_cpp)
    corri = prova_rocket_cpp.costruisci_corri()
    hash_di, forma = {}, None
    with tempfile.TemporaryDirectory() as d:
        ing = os.path.join(d, 'ing')
        with open(ing, 'w') as g:
            for c in range(o.cicli):
                if c == 0 or reset(c) != reset(c - 1):
                    g.write(f'{c} {"reset".encode().hex()} {reset(c):x}\n')
        if o.guasto:
            o.programmi = [rompi(o.programmi[0], os.path.join(d, 'rotto'), tab)]
        for nome in o.programmi:
            p = modello_rif.Programma.da_file(nome, tab)
            forma = forma or p
            testo = esporta.testo(p)
            with open(os.path.join(d, 'p.fnxm'), 'w') as g:
                g.write(testo)
            r = subprocess.run([corri, os.path.join(d, 'p.fnxm'), ing, str(o.cicli)], capture_output=True, text=True)
            if r.returncode:
                raise SystemExit(f'{nome}: corri: {r.stderr[-1500:]}')
            hash_di[nome] = [x.split()[1] for x in r.stdout.splitlines() if not x.startswith('stato ')]
            print(f'{os.path.basename(nome)}: {r.stderr.strip()}', flush=True)
        f0 = fnx.leggi_testo(open(o.fnx).read())
        f = fnx.leggi_testo(open(o.anticipato).read()) if o.anticipato else f0
        rif = interprete.Interprete(f)
        rif0 = interprete.Interprete(f0) if o.anticipato else None
        for c in range(o.cicli):
            rif.imposta({'reset': reset(c)})
            uscite = rif.valuta()
            rif.fronte()
            if rif0:
                rif0.imposta({'reset': reset(c)})
                u0 = rif0.valuta()
                rif0.fronte()
                s = rif.stato()
                if u0 != uscite or any(s.get(n) != v for n, v in rif0.stato().items()):
                    raise SystemExit(f'ciclo {c}: letture anticipate diverse dal chip originale')
            tutti = {x['nome']: rif.R[i] for i, x in f.regs.items()}
            tutti.update(rif.stato())
            h = veloce.hash_stato(forma, uscite, tutti)
            for nome, hh in hash_di.items():
                if hh[c] != h and o.guasto:
                    print(f'guasto preso al ciclo {c}')
                    return
                if hh[c] != h:
                    raise SystemExit(f'{os.path.basename(nome)}: ciclo {c}: stato diverso dall\'interprete')
        if o.guasto:
            raise SystemExit('guasto NON preso')
        print(f'{len(hash_di)} programmi, {o.cicli} cicli: stato uguale all\'interprete a ogni ciclo, hash finale {h[:16]}')


if __name__ == '__main__':
    main()
