"""Prove del compilatore per F FPGA (FRA-FPGA.md §3, prova 2): il programma con F > 1 (scritto su file e riletto)
eseguito nel modello di riferimento (che si ferma a ogni regola dell'ISA: caselle scritte una volta, posti dell'host,
copie fra FPGA uguali al padrone dopo lo scambio) e, con DOPPIO, nel modello C++; uscite e stato per nome uguali
all'interprete della fase 1 sul FNX-IR ORIGINALE a ogni ciclo.

1. circuiti a caso di `test_anticipa` (valori iniziali anche diversi da 0, catene, letture non anticipabili), F 2-8,
   k 1-4, L 1, 3, 14; metà divisi da KaHyPar e metà con i vertici messi a caso nelle FPGA;
2. con `--fase1`: i casi della fase 1 con F = 2, 4 e 8 (servono CIRCT e Verilator nel PATH, come test_compila_fase1);
3. un circuito senza iperarchi (registri indipendenti) diviso in 2 FPGA (guardia di KaHyPar);
4. un ingresso del chip che comincia con `x:` si ferma; una DivisioneFpga già fatta dà lo stesso programma; una
   DivisioneFpga fatta su `anticipa(f)` per un circuito con catene (FNX-IR diverso da quello compilato) si ferma;
5. due compilazioni dello stesso circuito danno lo stesso programma (sha256); con F = 1 e `catene=False`
   `compila_fpga` dà lo stesso programma di `compila` di oggi, e con `catene=True` lo stesso su un circuito senza
   catene da almeno N_MIN;
6. (T6, CATENE-MUX.md prova 4) circuiti con catene di priorità lunghe (`test_catene_mux.circuito`, catene 8-300),
   F 2, 4, 8, contro l'interprete sul FNX-IR originale.

Uso (da compilatore/, venv con KaHyPar): /home/claude/strumenti/venv/bin/python test/test_compila_fpga.py [N] [--fase1]
"""
import argparse
import hashlib
import json
import os
import random
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'motore'))
import test_anticipa as TA  # noqa: E402
import test_catene_mux as TCM  # noqa: E402
import catene_mux  # noqa: E402
import anticipa as ANT  # noqa: E402
import bilancia  # noqa: E402
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import dividi_fpga  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402
import modello_rif  # noqa: E402

CF = compila_fpga          # test_guasti_fpga.py lo sostituisce con una copia guasta
DF = dividi_fpga
DOPPIO = False
TAB = ISA.leggi_tabella()


class Diverso(Exception):
    pass


def confronta(f, F, k, L, cicli=25, seme=0, a_caso=None):
    """compila per F FPGA, scrive e rilegge il programma, lo esegue e lo confronta con l'interprete; dà info."""
    div = (lambda g: DF.dividi_fpga(g, F, a_caso=a_caso)) if a_caso is not None else None
    doc, prog, info = CF.compila_fpga(f, F, k=k, L=L, tab=TAB, divisione=div)
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, TAB)
        p = modello_rif.Programma.da_file(nome, TAB)
    macchine = [modello_rif.Macchina(p)]
    if DOPPIO:
        sys.path.insert(0, os.path.join(QUI, '..', '..', 'modello'))
        import veloce
        macchine.append(veloce.Macchina(p))
    rif = interprete.Interprete(f)
    r = random.Random(seme)
    for c in range(cicli):
        val = {n: r.getrandbits(w) for _i, n, w in f.ingressi}
        rif.imposta(val)
        atteso = rif.valuta()
        rif.fronte()
        stato = rif.stato()
        for m in macchine:
            if val:
                m.scrivi_ingressi(val)
            s = m.vcycle()
            if s['uscite'] != atteso:
                raise Diverso(f'ciclo {c}: uscite diverse')
            for n, v in stato.items():
                if s['registri'].get(n, s['memorie'].get(n)) != v:
                    raise Diverso(f'ciclo {c}: {n} diverso')
    return info


def sha(doc, prog):
    return hashlib.sha256((json.dumps(doc, sort_keys=True) + repr(sorted(prog.items()))).encode()).hexdigest()


def casuali(n, seme=0):
    uguali, parole, a_caso_n, copie_init = 0, 0, 0, 0
    for s in range(seme, seme + n):
        f = TA.circuito(random.Random(s))
        r = random.Random(s)
        F, k, L = r.choice([2, 3, 4, 8]), r.choice([1, 2, 4]), r.choice([1, 3, 14])
        a_caso = random.Random(s) if s % 2 else None
        try:
            info = confronta(f, F, k, L, seme=s, a_caso=a_caso)
        except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi):
            continue                                   # non sta in k core: non è una differenza
        uguali += 1
        parole += info['parole_scambiate']
        a_caso_n += a_caso is not None
        copie_init += info['parole_scambiate'] > 0 and any(d['init'] for d in f.regs.values())
    return uguali, parole, a_caso_n, copie_init


def senza_iperarchi():
    f = fnx.Fnx()
    f.nome, f.clock = 'sep', 'clk'
    i = f.ingresso('i', 4)
    for j in range(4):
        r = f.registro(f'r{j}', 4, j)
        f.prossimo(r, f.op('xor', 4, [r, i]))
    f.uscita('o', f.op('xor', 4, [i, i]))                # un'uscita che legge solo l'ingresso: nessun iperarco
    f = fnx.leggi_testo(f.testo())
    info = confronta(f, 2, 1, 3)
    assert info['divisione'] == 'guardia' and info['km1'] == 0 and len([x for x in info['operazioni_fpga'] if x]) == 2, info
    return info


def rami_della_chiamata():
    """un ingresso del chip col prefisso delle copie si ferma con ErroreCompilaFpga; una DivisioneFpga già fatta (sul
    FNX-IR con tutte le letture anticipate) dà lo stesso programma della funzione che la fa."""
    f = fnx.Fnx()
    f.nome, f.clock = 'x', 'clk'
    i = f.ingresso(CF.COPIA + 'a', 4)
    r = f.registro('a', 4, 0)
    f.prossimo(r, f.op('xor', 4, [r, i]))
    f.uscita('o', r)
    try:
        CF.compila_fpga(fnx.leggi_testo(f.testo()), 2, k=1, L=3, tab=TAB)
    except CF.ErroreCompilaFpga:
        pass
    else:
        raise AssertionError('ingresso col prefisso delle copie accettato')
    f = TA.circuito(random.Random(5))
    g, _l = ANT.anticipa(f)
    d = DF.dividi_fpga(g, 2, a_caso=random.Random(5))
    a = CF.compila_fpga(f, 2, k=2, L=3, tab=TAB, divisione=d)
    b = CF.compila_fpga(f, 2, k=2, L=3, tab=TAB, divisione=lambda g: DF.dividi_fpga(g, 2, a_caso=random.Random(5)))
    assert sha(a[0], a[1]) == sha(b[0], b[1]), 'una DivisioneFpga data non dà il programma della funzione'
    assert a[2]['divisione'] == 'a caso', a[2]['divisione']


def stesso_programma(f):
    a = CF.compila_fpga(f, 2, k=2, L=3, tab=TAB)
    b = CF.compila_fpga(f, 2, k=2, L=3, tab=TAB)
    assert sha(a[0], a[1]) == sha(b[0], b[1]), 'due compilazioni danno programmi diversi'
    W, _ = bilancia.bilancia(legalizza.legalizza(f))
    c = compila.compila(W, k=2, L=3, tab=TAB)
    d = CF.compila_fpga(f, 1, k=2, L=3, tab=TAB, catene=False)
    assert sha(c[0], c[1]) == sha(d[0], d[1]), 'con F = 1 e catene=False compila_fpga non dà il programma di compila'
    assert catene_mux.catene_mux(f)[0] is f, 'il circuito della prova ha catene: scegline un altro'
    e = CF.compila_fpga(f, 1, k=2, L=3, tab=TAB)
    assert sha(c[0], c[1]) == sha(e[0], e[1]), 'senza catene, catene=True cambia il programma'


def divisione_sbagliata():
    """una DivisioneFpga fatta su anticipa(f) di un circuito con catene: il FNX-IR compilato è un altro, si ferma."""
    for s in range(50):
        f, attese = TCM.circuito(random.Random(s), catene_mux.N_MIN)
        if attese:
            break
    g, _l = ANT.anticipa(f)
    d = DF.dividi_fpga(g, 2, a_caso=random.Random(1))
    try:
        CF.compila_fpga(f, 2, k=4, L=3, tab=TAB, divisione=d)
    except CF.ErroreCompilaFpga:
        pass
    else:
        raise AssertionError('divisione fatta su un altro FNX-IR accettata')
    g2, _l = ANT.anticipa(catene_mux.catene_mux(f)[0])          # quella giusta passa
    CF.compila_fpga(f, 2, k=4, L=3, tab=TAB, divisione=DF.dividi_fpga(g2, 2, a_caso=random.Random(1)))


def con_catene(n, seme=0):
    """circuiti con catene lunghe, F 2, 4, 8, contro l'interprete sul FNX-IR originale."""
    uguali, mux, non_stanno = 0, 0, 0
    for s in range(seme, seme + n):
        r = random.Random(s)
        f, _a = TCM.circuito(random.Random(s), catene_mux.N_MIN)
        F, k = r.choice([2, 4, 8]), r.choice([2, 4])
        a_caso = random.Random(s) if s % 2 else None
        try:
            info = confronta(f, F, k, 3, seme=s, a_caso=a_caso)
        except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi):
            non_stanno += 1
            continue
        uguali += 1
        mux += info['catene']['mux']
        # la trasformazione è davvero applicata: l'albero aggiunge n − 1 `or` per catena; `anticipa` tiene tutte le
        # operazioni tranne le letture anticipate e può ricopiarne (il cono di un indirizzo che passa per un albero),
        # quindi nel FNX-IR compilato ci sono almeno gli `or` di f più mux − catene (una catena non applicata: 0 in più)
        n_or = lambda h: sum(1 for o in h.nodi.values() if o[0] == 'or')                  # noqa: E731
        attesi = n_or(f) + info['catene']['mux'] - info['catene']['catene']
        assert n_or(info['fnx']) >= attesi, f'seme {s}: {n_or(info["fnx"])} `or` nel FNX-IR compilato, attesi almeno {attesi}'
    return uguali, mux, non_stanno


def prepara_con_catene():
    """F = 1: `prepara` con le catene accese deve dare un FNX-W diverso e un cammino più corto di catene=False."""
    import mgen
    for s in range(50):
        f, attese = TCM.circuito(random.Random(s), catene_mux.N_MIN)
        if attese >= 16:
            break
    else:
        raise AssertionError('nessun circuito con almeno 16 mux in catene senza rotture nei primi 50 semi')
    a, b = CF.prepara(f, catene=True), CF.prepara(f, catene=False)
    ca, cb = mgen.cammino(a), mgen.cammino(b)
    assert ca < cb, f'prepara con le catene non accorcia il cammino ({ca} contro {cb})'
    return ca, cb


def fase1(cicli):
    import test_casi_fase1 as TCF
    uguali, non_stanno = 0, []
    with tempfile.TemporaryDirectory() as d:
        for j, (nome, f) in enumerate(TCF.casi_fase1(d)):
            for F, k, L in ((2, 2, 14), (4, 1, 1), (8, 1, 3)):
                try:
                    confronta(f, F, k, L, cicli=cicli, seme=j)
                    uguali += 1
                except (compila.ErroreCompila, compila.ErroreCalendario, compila.ErroreDividi) as e:
                    non_stanno.append((nome, F, k, str(e)[:60]))
    return uguali, non_stanno


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument('n', nargs='?', type=int, default=300)
    p.add_argument('--seme', type=int, default=0)
    p.add_argument('--fase1', action='store_true')
    p.add_argument('--cicli', type=int, default=40)
    a = p.parse_args(argv)
    uguali, parole, a_caso_n, copie_init = casuali(a.n, a.seme)
    print(f'test_compila_fpga: {uguali} circuiti a caso uguali all\'interprete ({a_caso_n} con la divisione a caso), '
          f'{parole} parole scambiate in tutto, {copie_init} con scambi e valori iniziali diversi da 0')
    # come test_sposta: una compilazione che fallisce non deve passare in silenzio (oggi stanno tutti, MISURATO)
    assert uguali >= 0.9 * a.n, f'solo {uguali} circuiti su {a.n} compilati'
    assert parole > 0 and copie_init > 0
    info = senza_iperarchi()
    print(f'test_compila_fpga: circuito senza iperarchi diviso in 2 FPGA: uguale, operazioni per FPGA {info["operazioni_fpga"]}')
    rami_della_chiamata()
    print('test_compila_fpga: ingresso col prefisso delle copie fermato; DivisioneFpga data uguale alla funzione')
    stesso_programma(TA.circuito(random.Random(3)))
    print('test_compila_fpga: due compilazioni uguali; con F = 1 lo stesso programma di compila (catene=False, e '
          'catene=True senza catene)')
    divisione_sbagliata()
    print('test_compila_fpga: divisione fatta su un altro FNX-IR fermata; quella giusta passa')
    ca, cb = prepara_con_catene()
    print(f'test_compila_fpga: F = 1, prepara con le catene: cammino {cb} -> {ca}')
    u, mux, ns = con_catene(max(20, a.n // 5), a.seme)
    print(f'test_compila_fpga: circuiti con catene lunghe, F 2/4/8: {u} uguali all\'interprete, {mux} mux in catene '
          f'trasformate, {ns} che non stanno in k core')
    assert u > 0 and mux > 0 and ns == 0, (u, mux, ns)      # oggi stanno tutti (MISURATO)
    if a.fase1:
        u, ns = fase1(a.cicli)
        print(f'test_compila_fpga: casi della fase 1 con F = 2, 4 e 8: {u} compilazioni uguali all\'interprete, '
              f'{len(ns)} che non stanno: {ns}')
        # REGISTRI.md §2 punto 7: le stesse 3 di prima (risultati/catene-mux.txt riga 13), ora fermate dal riparto
        assert [(n, F, k) for n, F, k, _m in ns] == [('F_LARGO', 2, 2), ('F_LARGO', 4, 1), ('F_LARGO', 8, 1)], ns
        assert all('riparto dei registri' in m for *_x, m in ns), ns
    return 0


if __name__ == '__main__':
    sys.exit(main())
