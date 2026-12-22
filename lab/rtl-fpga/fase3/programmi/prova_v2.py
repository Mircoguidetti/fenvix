"""P2: un chip vero compilato in v2 (`compila_v2.py`) dà lo stesso calendario della v1 e lo stesso stato dell'interprete.

1. Compila il FNX-IR con il compilatore di oggi (v1) e scrive sha256 del FNX-IR, k e VCPL.
2. Lo ricompila con lo stesso k e la scelta dei registri a due parti (v2): stesso VCPL e, core per core, la stessa
   sequenza di istruzioni (ciclo, codice, campi che non sono registri); diversi solo i numeri dei registri.
3. Il programma v2 passa i controlli del modello v2 (`fase3/modello/modello_rif.py`, regola del banco diviso) e lo
   scrive in `--uscita` (`NOME.fnxp.json` + `.fnxp.bin`).
4. PicoRV32 (`--pico`): il modello C++ v2 (`fase3/modello/veloce.py`) col banco reattivo della fase 1 gira fino alla
   fine del firmware; a ogni ciclo lo sha256 dello stato per nome è uguale a quello dell'interprete della fase 1; testo
   e valore finale del firmware uguali a quelli della fase 1 (come `fase2/modello/prova_pico_cpp.py`).
   Con `--cicli-rif N` (Rocket) lo stesso confronto con l'interprete per N cicli con il reset per i primi 20.

Uso: venv/python fase3/programmi/prova_v2.py FNX [--k K] [--pico FIRMWARE] [--cicli N] [--uscita NOME]
"""
import argparse
import hashlib
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
MOD = os.path.abspath(os.path.join(QUI, '..', 'modello'))
sys.path[:0] = [MOD]
import isa as ISA  # noqa: E402  (prima del compilatore: il modulo `isa` e `modello_rif` sono quelli della fase 3)
import modello_rif  # noqa: E402
import veloce  # noqa: E402
sys.path[:0] = [os.path.join(QUI, '..', '..', 'fase1', 'fnxir'), os.path.join(QUI, '..', '..', 'fase1', 'banco')]
import fnx  # noqa: E402
import interprete  # noqa: E402
import compila_v2  # noqa: E402

assert os.path.abspath(modello_rif.__file__).startswith(MOD) and os.path.abspath(ISA.__file__).startswith(MOD)


ATTESO = {'testo': 'ok\n', 'fine': 3331305460, 'cicli': 621533}     # fase 1 (RIPORTATO da prova_pico_cpp.py)


def sequenza(tab, prog):
    """per core: [(ciclo, nome, campi che non sono registri)]."""
    out = {}
    for fc, parole in prog.items():
        t, s = 0, []
        for w in parole:
            nome, v = ISA.decodifica(tab, w)
            s.append((t, nome, tuple(sorted((c, x) for c, x in v.items() if c not in ISA.REGISTRI))))
            t += v['n'] if nome == 'NOP' else 1
        out[fc] = s
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('--k', type=int)
    a.add_argument('--L', type=int, default=14)
    a.add_argument('--Rn', type=int, default=256)
    a.add_argument('--pico', help='firmware.bin: corsa intera col banco di PicoRV32')
    a.add_argument('--cicli', type=int, default=1000000)
    a.add_argument('--cicli-rif', type=int, default=0, help='senza --pico: cicli con il reset e l\'interprete')
    a.add_argument('--rtl', action='store_true', help='fase 3 P5: al posto del modello C++ il banco RTL (modello e core '
                   'RTL insieme, confronto ciclo per ciclo), sempre contro l\'interprete')
    a.add_argument('--ogni-n1', type=int, default=5000, help='con --rtl: lettura completa con la porta dell\'host ogni N '
                   'Vcycle (e dopo l\'ultimo)')
    a.add_argument('--cl', action='store_true', help='fase 3 P9: con --rtl, il core RTL dentro la CL (fnx_cl.sv) e '
                   'la finta shell F2: caricamento con XDMA, Vcycle con l\'OCL, XSEND con XDMA (fnx_host.c)')
    a.add_argument('--ogni-dma', type=int, default=5000, help='con --cl: stato intero letto con XDMA ogni N Vcycle')
    a.add_argument('--uscita', help='scrive il programma v2 in NOME.fnxp.json/.bin')
    a = a.parse_args()
    testo = open(a.fnx).read()
    print(f'FNX-IR {a.fnx}, sha256 {hashlib.sha256(testo.encode()).hexdigest()[:16]}', flush=True)
    f = fnx.leggi_testo(testo)
    tab = ISA.leggi_tabella()
    t0 = time.time()
    d1, p1, i1 = compila_v2.compila(f, k=a.k, L=a.L, v2=False, tab=tab)
    print(f'v1 (compilatore di oggi): k = {i1["k"]} (toro {i1["NX"]} x {i1["NY"]}), VCPL {i1["vcpl"]}, '
          f'registri per core max {max(i1["registri"].values())}, {time.time() - t0:.1f} s', flush=True)
    t0 = time.time()
    d2, p2, i2 = compila_v2.compila(f, k=i1['k'], L=a.L, Rn=a.Rn, v2=True, tab=tab)
    print(f'v2 (due parti, Rn = {a.Rn}): k = {i2["k"]}, VCPL {i2["vcpl"]}, {time.time() - t0:.1f} s', flush=True)
    assert (i2['k'], i2['NX'], i2['NY'], i2['vcpl']) == (i1['k'], i1['NX'], i1['NY'], i1['vcpl']), 'calendario diverso'
    assert sequenza(tab, p1) == sequenza(tab, p2), 'istruzioni diverse fra v1 e v2 (oltre ai registri)'
    print('stesso k, stesso VCPL, stesse istruzioni core per core (diversi solo i registri)', flush=True)
    p = modello_rif.Programma(d2, p2, tab)                # controlli del modello v2, regola delle parti compresa
    assert p.isa == 2 and p.Rn == a.Rn
    rete = p.R - p.Rn
    usati_p, usati_n = 0, 0
    for fc, k in p.core.items():
        for _c, nome, v, _t in k['prog']:
            if 'rd' in v:
                if nome == 'SEND':
                    usati_n = max(usati_n, v['rd'] - rete + 1)
                elif nome not in modello_rif.SENZA_RD:
                    usati_p = max(usati_p, v['rd'] + 1)
    print(f'modello v2: programma accettato; registro più alto scritto dalla pipeline r{usati_p - 1} (< {rete}), '
          f'dai SEND r{rete + usati_n - 1} (parte della rete {rete}-{p.R - 1})', flush=True)
    if a.uscita:
        modello_rif.scrivi_file(a.uscita, d2, p2, tab)
        print(f'scritto {a.uscita}.fnxp.json / .fnxp.bin', flush=True)
    if a.rtl:
        sys.path.insert(0, os.path.join(QUI, '..', 'banco'))
        import rtl
        t0 = time.time()
        if a.cl:
            import rtl_cl
            m = rtl_cl.Macchina(p, ogni_n1=a.ogni_n1, ogni_dma=a.ogni_dma)
            print(f'core RTL nella CL caricato dall\'host (fnx_host.c, XDMA e OCL della finta shell): {m.cicli_rtl} '
                  f'cicli, {time.time() - t0:.1f} s', flush=True)
        else:
            m = rtl.Macchina(p, ogni_n1=a.ogni_n1)
            print(f'core RTL caricato con la porta dell\'host: {m.cicli_rtl} cicli, {time.time() - t0:.1f} s', flush=True)
    else:
        m = veloce.Macchina(p)
    rif = interprete.Interprete(f)
    cicli, t_m = 0, 0.0
    if a.pico:
        from banco_pico import BancoPico
        banco = BancoPico(open(a.pico, 'rb').read())
        n = a.cicli
    else:
        banco, n = None, a.cicli_rif
    for k in range(n):
        ingressi = banco.ingressi(k) if banco else {x: (1 if (x == 'reset' and k < 20) else 0) for x in p.ingressi}
        x = time.time()
        m.scrivi_ingressi(ingressi)
        s = m.vcycle()
        t_m += time.time() - x
        rif.imposta(ingressi)
        uscite = rif.valuta()
        rif.fronte()
        tutti = {dd['nome']: rif.R[i] for i, dd in f.regs.items()}
        tutti.update(rif.stato())
        if veloce.hash_stato(p, uscite, tutti) != veloce.hash_stato(p, s['uscite'], {**s['registri'], **s['memorie']}):
            raise SystemExit(f'ciclo {k}: stato del modello C++ v2 diverso dall\'interprete')
        cicli = k + 1
        if banco:
            banco.osserva(k, s['uscite'])
            if banco.finito:
                break
    if n:
        print(f'{cicli} cicli: stato per nome del modello C++ v2 uguale all\'interprete a ogni ciclo '
              f'({cicli / max(t_m, 1e-9):.0f} Vcycle/s del modello' + (' e del core RTL insieme)' if a.rtl else ')'),
              flush=True)
    if a.rtl:
        t0 = time.time()
        m.confronta_n1()
        print(f'core RTL: effetti uguali al modello a ogni ciclo e stato intero uguale a ogni Vcycle ({cicli} Vcycle, '
              f'{m.cicli_rtl} cicli RTL); letture complete con la porta dell\'host: {m.letture_n1} (ogni '
              f'{a.ogni_n1} Vcycle e dopo l\'ultimo), l\'ultima in {time.time() - t0:.1f} s', flush=True)
        if a.cl:
            f = m.finta()
            print(f'finta shell: {f[0]} transazioni, la più lunga {f[1]} cicli dal suo invio (limite 2.000), '
                  f'{f[2]} oltre il limite, {f[3]} errori di protocollo; stato intero letto con XDMA ogni '
                  f'{a.ogni_dma} Vcycle', flush=True)
            if f[2] or f[3]:
                raise SystemExit('finta shell: transazioni oltre il limite o errori di protocollo')
    if banco:
        esito = {'testo': banco.testo, 'fine': banco.fine, 'cicli': cicli}
        uguale = esito == ATTESO
        print(f'firmware: {esito}; fase 1: {ATTESO}: {"uguale" if uguale else "DIVERSO"}', flush=True)
        if not uguale:                      # anche al tetto dei cicli: un firmware non finito è un errore (revisione P1-P2, R2)
            raise SystemExit(1)


if __name__ == '__main__':
    main()
