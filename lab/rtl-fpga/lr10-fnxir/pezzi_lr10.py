"""lr10-fnxir, punto 4: la compilazione di compila_fpga.py (fase 2, k dato) una FPGA alla volta, ognuna in un processo suo,
per stare in memoria. Le funzioni sono quelle della fase 2, da fuori: pezzo, legalizza, bilancia, compila.compila,
sposta_piu_lente. Non si uniscono i programmi (unisci): il VCPL della macchina è il più alto delle FPGA (compila_fpga.py).

  python -I pezzi_lr10.py prepara FNX DIVISIONE.pkl CARTELLA          un file per FPGA: il suo FNX-IR e le sue caselle
  python -I pezzi_lr10.py compila CARTELLA P K                         VCPL senza e con spostamento -> CARTELLA/kK-pP.json
  python -I pezzi_lr10.py riassumi CARTELLA K ATT.txt USCITA.txt       le righe che legge fase3a/conto/otto.py --matrice
                                                                       (coppie da ATT.txt, uscita di misura_lr10.py)
Prova: prova_pezzi.sh confronta con compila_fpga intero sul 3x3 (stessi VCPL, FPGA per FPGA).
"""
import json
import os
import pickle
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(QUI, '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import anticipa as ANT  # noqa: E402
import bilancia  # noqa: E402
import catene_mux  # noqa: E402
import compila  # noqa: E402
import compila_fpga as CF  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402

F, L = 8, 14


def prepara(nome, div, cartella):
    s = pickle.load(open(div, 'rb'))
    c = catene_mux.catene_mux(fnx.leggi_testo(open(nome).read()))[0]
    g, letture = ANT.anticipa(c)
    d = DF.dividi_fpga(g, F, fissa=s['blocco_pozzo'])
    if d.impronta != s['impronta']:
        sys.exit('FNX-IR diviso diverso da quello della divisione salvata')
    nome_d = {n: i for i, n in letture.items()}
    id_d = {r['nome']: i for i, r in g.regs.items()}
    tagl = [nome_d[n] for n in nome_d if any(id_d[n] in d.letti[p] for p in range(F) if p != d.fpga_reg[id_d[n]])]
    fissa = d.blocco_pozzo
    del g, d
    g, _l = ANT.anticipa(c, solo=tagl)
    del c
    d = DF.dividi_fpga(g, F, fissa=fissa)
    os.makedirs(cartella, exist_ok=True)
    letto = set()
    for p in range(F):                              # come compila_fpga: prima tutti i pezzi, poi le caselle
        h, esterni = CF.pezzo(g, d, p)
        letto |= set(esterni)
        open(os.path.join(cartella, f'p{p}.fnx'), 'w').write(h.testo())
        del h
    caselle = [dict() for _ in range(F)]
    for i, r in g.regs.items():
        if r['nome'] in letto:
            o = d.fpga_reg[i]
            for j in range(-(-r['larghezza'] // 16)):
                caselle[o][(r['nome'], j)] = len(caselle[o])
    for p in range(F):
        pickle.dump(caselle[p], open(os.path.join(cartella, f'p{p}.caselle.pkl'), 'wb'))
    print(f"pezzi scritti; caselle {[len(c) for c in caselle]}; picco "
          f"{resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} MiB")


def compila_uno(cartella, p, k):
    t = time.time()
    h = fnx.leggi_testo(open(os.path.join(cartella, f'p{p}.fnx')).read())
    caselle = pickle.load(open(os.path.join(cartella, f'p{p}.caselle.pkl'), 'rb'))
    W, _b = bilancia.bilancia(legalizza.legalizza(h))
    esporta = {x: caselle[(s['nome'], j)] for s in W.stato.values() for j, x in enumerate(s['parole'])
               if (s['nome'], j) in caselle}
    tab = ISA.leggi_tabella()
    ris = {'fpga': p, 'k': k, 'operazioni': len(h.nodi)}
    del h
    try:
        r = compila.compila(W, k=k, L=L, tab=tab, lut=True, esporta=esporta, sposta=False)
        ris['vcpl_prima'], ris['ist_prima'] = r[2]['vcpl'], [len(x) for x in r[1].values()]
        # lo spostamento di una FPGA da sola: stessa funzione della fase 2, con una lista di una FPGA
        lista = [r]
        fatto = CF.sposta_piu_lente([(W, esporta)], lista, k, L, tab, True)
        ris['vcpl_dopo'], ris['tenuto'] = lista[0][2]['vcpl'], bool(fatto and fatto[0][2])
        ris['ist_dopo'] = [len(x) for x in lista[0][1].values()]
        ris['riparto_registri'] = 'riparto_registri' in lista[0][2]
    except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi) as e:
        ris['errore'] = f'{type(e).__name__}: {str(e)[:300]}'
    ris['secondi'] = round(time.time() - t)
    ris['picco_mib'] = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024
    json.dump(ris, open(os.path.join(cartella, f'k{k}-p{p}.json'), 'w'))
    print({a: b for a, b in ris.items() if not a.startswith('ist_')})


def riassumi(cartella, k, att, uscita):
    x = [json.load(open(os.path.join(cartella, f'k{k}-p{p}.json'))) for p in range(F)]
    err = [y for y in x if 'errore' in y]
    righe = [('k', k)]
    if err:
        righe += [('compilazione_fermata', f"FPGA {y['fpga']}: {y['errore']}") for y in err]
    else:
        v = [y['vcpl_prima'] for y in x]            # la regola di sposta_piu_lente, sulle 8 FPGA
        fatte, spostate = set(), set()
        while True:
            p = max(range(F), key=lambda p: (v[p], -p))
            if p in fatte:
                break
            fatte.add(p)
            if not x[p]['tenuto']:
                break
            v[p] = x[p]['vcpl_dopo']
            spostate.add(p)
        ist = [y['ist_dopo' if y['fpga'] in spostate else 'ist_prima'] for y in x]
        righe += [('vcpl', max(v)), ('vcpl_senza_sposta', max(y['vcpl_prima'] for y in x)),
                  ('vcpl_fpga', ' '.join(map(str, v))), ('istruzioni', sum(map(sum, ist))),
                  ('istruzioni_core_piu_pieno', max(map(max, ist))),
                  ('core_usati', ' '.join(str(len(y)) for y in ist)),
                  ('riparto_registri', ' '.join(str(y['fpga']) for y in x if y['riparto_registri']) or 'nessuna')]
    righe += [('secondi_fpga', ' '.join(str(y['secondi']) for y in x)), ('picco_mib_fpga', ' '.join(str(y['picco_mib']) for y in x))]
    righe += [tuple(r.rstrip('\n').split(' ', 1)) for r in open(att) if r.startswith('coppie_da_')]
    testo = ''.join(f'{a} {b}\n' for a, b in righe)
    open(uscita, 'w').write(testo)
    print(testo, end='')


if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['prepara'] and len(a) == 4:
        prepara(*a[1:])
    elif a[:1] == ['compila'] and len(a) == 4:
        compila_uno(a[1], int(a[2]), int(a[3]))
    elif a[:1] == ['riassumi'] and len(a) == 5:
        riassumi(a[1], int(a[2]), a[3], a[4])
    else:
        sys.exit(__doc__)
