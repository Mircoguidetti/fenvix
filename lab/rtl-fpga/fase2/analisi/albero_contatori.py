"""Misura A2 (REGISTRI.md §4, "da misurare insieme ad A"): dopo il riparto dei registri, quanto costa l'albero che
legge i 2.048 contatori `tl2axi4/count*` del 64 core? Tre cose:
  1. parole scambiate fra FPGA che sono contatori (sul totale e nella coppia di FPGA più carica);
  2. chi legge i contatori: operazioni del FNX-IR compilato che li leggono, in quante FPGA sta ognuna (la divisione
     fra FPGA copia operazioni), padrone dei contatori;
  3. VCPL: in ogni FPGA che legge i contatori, i core che ne tengono le copie (dove sta l'albero), con le parole di
     programma e l'istante in cui finiscono nel Vcycle, contro il core che finisce per ultimo (dà il VCPL della FPGA)
     e il VCPL della macchina (la FPGA più lenta).
Il compilatore non si tocca: in questo processo si avvolgono compila_fpga.unisci (caselle: nome della parola di ogni
casella scambiata), dividi_fpga (FNX-IR e divisione compilati), compila.compila (quale FPGA si compila) e
compila.pianifica (fine di ogni core nel calendario vero), poi si chiamano gli originali. Con --con-sposta la FPGA più lenta si ricompila: la fine per core non vale.
Limite: i core si trovano dalle copie dei contatori (ingressi `x:`), quindi solo nelle FPGA che non sono padrone di
quei contatori; i lettori locali nella FPGA padrone e i nodi interni dell'albero non sono localizzati.
Uso (da fase2/, venv con KaHyPar): venv/python analisi/albero_contatori.py FILE.fnx F K [--con-sposta]
"""
import argparse
import collections
import hashlib
import os
import resource
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402

CONTATORE = 'tl2axi4/count'
PRESO = {'fine': {}}
_unisci = compila_fpga.unisci
_compila = compila.compila
_pianifica = compila.pianifica
ORA = [-1]                      # FPGA compilata ora (compila_fpga le compila in ordine, una chiamata per FPGA)


def compila_contando(W, **kw):
    ORA[0] += 1
    return _compila(W, **kw)


def pianifica(W, div, L, esporta=None, solo_conto=False):
    """tiene, per la FPGA di ora, la fine di ogni core nell'ultimo calendario vero (non i conti del riparto): come
    `calendario.pianifica` calcola il VCPL, t + L (+ salti + 1 per invii e copie) del nodo che finisce per ultimo"""
    P = _pianifica(W, div, L, esporta, solo_conto=solo_conto)
    if not solo_conto:
        fine = collections.Counter()
        for z in P.nodi:
            fine[z.core] = max(fine[z.core], z.t + (L + z.h + 1 if z.tipo in ('invio', 'copia') else L))
        PRESO['fine'][ORA[0]] = (P.vcpl, fine)
    return P


_dividi_fpga = compila_fpga.DF.dividi_fpga


def dividi_fpga(g, F, **kw):
    """tiene l'ultima divisione fra FPGA (quella compilata) e il suo FNX-IR"""
    d = _dividi_fpga(g, F, **kw)
    PRESO['g'], PRESO['d'] = g, d
    return d


compila.compila = compila_contando
compila.pianifica = pianifica
compila_fpga.DF.dividi_fpga = dividi_fpga


def unisci(g, d, pezzi, risultati, caselle):
    PRESO['caselle'], PRESO['risultati'] = caselle, risultati
    doc, prog, scambi = _unisci(g, d, pezzi, risultati, caselle)
    PRESO['scambi'] = scambi
    return doc, prog, scambi


compila_fpga.unisci = unisci


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int)
    a.add_argument('k', type=int)
    a.add_argument('--con-sposta', action='store_true')
    a = a.parse_args()
    testo = open(a.fnx).read()
    print(f'# {a.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]}), F {a.F}, k {a.k}, '
          f'spostamento {"sì" if a.con_sposta else "no"}', flush=True)
    t = time.time()
    _doc, prog, info = compila_fpga.compila_fpga(fnx.leggi_testo(testo), a.F, k=a.k, sposta=a.con_sposta)
    if not a.con_sposta:        # con lo spostamento la FPGA più lenta si ricompila: la fine per core non si stampa
        assert ORA[0] == a.F - 1, ('compilazioni', ORA[0] + 1)
        assert [PRESO['fine'][p][0] for p in range(a.F)] == info['vcpl_fpga'], 'VCPL per FPGA diversi'
    nome_di = [{v: n for n, v in c.items()} for c in PRESO['caselle']]
    coppie_tutte, coppie_cont = collections.Counter(), collections.Counter()
    nomi_cont = set()
    for (o, s), dest in PRESO['scambi'].items():
        nome = nome_di[o][s][0]
        for p in {x[0] for x in dest}:
            coppie_tutte[(o, p)] += 1
            if CONTATORE in nome:
                coppie_cont[(o, p)] += 1
                nomi_cont.add(nome)
    assert sum(coppie_tutte.values()) == info['parole_scambiate'], 'conto delle parole diverso da compila_fpga'
    piu = coppie_tutte.most_common(1)[0]
    print(f'parole scambiate {info["parole_scambiate"]}; dei contatori {sum(coppie_cont.values())} '
          f'({len(nomi_cont)} registri), per coppia (da, a) {dict(coppie_cont)}; coppia più carica {piu}, '
          f'di cui contatori {coppie_cont[piu[0]]}; coppie con contatori, parole in tutto: '
          f'{ {c: coppie_tutte[c] for c in coppie_cont} }', flush=True)
    g, d = PRESO['g'], PRESO['d']
    cont = {i for i, r in g.regs.items() if CONTATORE in r['nome']}
    lettori = {n for n, (_op, _w, args, _k) in g.nodi.items() if cont & set(args)}
    in_quante = collections.Counter(p for n in lettori for p in range(a.F) if n in d.ops[p])
    copie = collections.Counter(sum(n in d.ops[p] for p in range(a.F)) for n in lettori)
    print(f'nel FNX-IR compilato: {len(cont)} registri contatori, letti da {len(lettori)} operazioni '
          f'{dict(collections.Counter(g.nodi[n][0] for n in lettori))}; operazioni che li leggono per FPGA '
          f'{dict(sorted(in_quante.items()))}; in quante FPGA sta ogni operazione che li legge (copie della divisione '
          f'fra FPGA) {dict(sorted(copie.items()))}; padrone dei contatori per FPGA '
          f'{dict(collections.Counter(d.fpga_reg[i] for i in cont))}', flush=True)
    for p in sorted({p for _o, p in coppie_cont}):
        doc_p = PRESO['risultati'][p][0]
        per_core = collections.Counter()
        for nome, v in doc_p['ingressi'].items():
            if nome.startswith(compila_fpga.COPIA) and CONTATORE in nome:
                for posti in v['parole']:
                    for posto in posti:
                        per_core[posto[1]] += 1
        istr = {c: len(x) for (q, c), x in prog.items() if q == p}
        _v, fine = (None, {}) if a.con_sposta else PRESO['fine'].get(p, (None, {}))
        ultimo = max(fine, key=lambda c: (fine[c], -c)) if fine else None
        print(f'FPGA {p}: VCPL {info["vcpl_fpga"][p]} (macchina {info["vcpl"]}, seconda più lenta '
              f'{sorted(info["vcpl_fpga"])[-2]}); core con copie dei contatori {len(per_core)}: '
              f'{ {c: (n, istr.get(c, 0), fine.get(c)) for c, n in per_core.most_common()} } '
              f'(core: parole, parole di programma, fine nel Vcycle{" (non misurata: --con-sposta)" if a.con_sposta else ""}); core che finisce per ultimo {ultimo} ' +
              (f'(fine {fine.get(ultimo)}, copie dei contatori {per_core.get(ultimo, 0)}); ' if fine else '(non misurato: --con-sposta); ') +
              f'parole di programma max fra i core della FPGA {max(istr.values())}; '
              f'riparto {info["riparto_registri"].get(p, {}).get("prima")} -> '
              f'{info["riparto_registri"].get(p, {}).get("dopo")}', flush=True)
    print(f'in tutto {time.time() - t:.0f} s, picco {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} MiB',
          flush=True)


if __name__ == '__main__':
    main()
