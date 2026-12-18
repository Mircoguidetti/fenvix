#!/usr/bin/env python3
"""Elenco dei file di un bersaglio FuseSoC di OpenTitan, senza FuseSoC (solo lettura dei .core, nessuna modifica).

Uso: python3 elenco_file.py <radice_opentitan> <nome_core> <target> [flag ...]
Esempio: python3 elenco_file.py ot lowrisc:dv:uart_sim sim tool_verilator
Stampa: righe "+incdir+<cartella>" e poi i file .sv/.svh/.v nell'ordine delle dipendenze (prima le dipendenze).
Le espressioni condizionali dei .core ("flag ? (a)" e "!flag ? (a)") si valutano con i flag dati.
I core "virtuali" si risolvono con il primo fornitore trovato, preferendo prim_generic (come fa dvsim per la simulazione).
"""
import os, re, sys, yaml

def nome_senza_versione(n):
    n = n.strip().lstrip('~^=<>')
    parti = n.split(':')
    return ':'.join(parti[:3]) if len(parti) >= 3 else n

def carica_core(radice):
    cores, virtuali = {}, {}
    for d, _, fs in os.walk(radice):
        for f in fs:
            if not f.endswith('.core'):
                continue
            p = os.path.join(d, f)
            try:
                with open(p) as h:
                    testo = h.read()
                if not testo.startswith('CAPI=2'):
                    continue
                y = yaml.safe_load(testo.split('\n', 1)[1])
            except Exception as e:
                print(f'# core illeggibile {p}: {e}', file=sys.stderr)
                continue
            if not y or 'name' not in y:
                continue
            n = nome_senza_versione(y['name'])
            cores[n] = (p, y)
            for v in y.get('virtual', []) or []:
                virtuali.setdefault(nome_senza_versione(v), []).append(n)
    return cores, virtuali

def valuta(voce, flag):
    """Restituisce la lista di nomi da una voce che può essere condizionale."""
    voce = str(voce).strip()
    m = re.match(r'^(!?)([\w]+)\s*\?\s*\((.*)\)$', voce)
    if m:
        neg, f, dentro = m.groups()
        vero = (f in flag) != (neg == '!')
        return [x for x in dentro.split()] if vero else []
    return [voce]

def risolvi(radice, inizio, target, flag):
    cores, virtuali = carica_core(radice)
    visti, ordine_file, incdir, mancanti = set(), [], [], []
    def scegli(n):
        if n in cores:
            return n
        if n in virtuali:
            prov = sorted(virtuali[n], key=lambda x: (0 if 'generic' in x else 1, x))
            return prov[0]
        return None
    def visita(n, tgt):
        n0 = scegli(nome_senza_versione(n))
        if n0 is None:
            mancanti.append(n); return
        if n0 in visti:
            return
        visti.add(n0)
        p, y = cores[n0]
        base = os.path.dirname(p)
        targets = y.get('targets', {}) or {}
        t = targets.get(tgt) or targets.get('default') or {}
        filesets = []
        for v in t.get('filesets', []) or []:
            filesets += valuta(v, flag)
        for fsn in filesets:
            fs = (y.get('filesets', {}) or {}).get(fsn, {}) or {}
            for dep in fs.get('depend', []) or []:
                for d in valuta(dep, flag):
                    visita(d, tgt)
            for f in fs.get('files', []) or []:
                inc = False
                if isinstance(f, dict):
                    (f, attr), = f.items()
                    inc = bool((attr or {}).get('is_include_file'))
                for ff in valuta(f, flag):
                    path = os.path.normpath(os.path.join(base, ff))
                    if inc or path.endswith('.svh'):
                        dd = os.path.dirname(path)
                        if dd not in incdir:
                            incdir.append(dd)
                    elif re.search(r'\.(sv|v)$', path) and path not in ordine_file:
                        ordine_file.append(path)
    visita(inizio, target)
    return incdir, ordine_file, mancanti

if __name__ == '__main__':
    radice, inizio, target = sys.argv[1:4]
    flag = set(sys.argv[4:])
    incdir, files, mancanti = risolvi(radice, inizio, target, flag)
    for d in incdir:
        print(f'+incdir+{d}')
    for f in files:
        print(f)
    for m in mancanti:
        print(f'# MANCA {m}', file=sys.stderr)
