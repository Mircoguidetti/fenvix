"""G0: dal tempo misurato per ciclo (misure.csv di misura.sh) al costo del banco UVM per ciclo e alla velocità su lr10.

Cosa si conta (tutto per ciclo di PicoRV32, su questa macchina, un thread):
  t(v)      = media dei secondi di orologio della variante v / cicli (621.533), MISURATO;
  B_uvm     = costo del banco UVM per ciclo, in due modi indipendenti:
              (1) t(rtl-uvmXX) - t(rtl-base)   chip in Verilator, banco UVM contro banco semplice;
              (2) t(gus-uvmXX) - t(gus-base)   chip dietro il guscio, banco UVM contro banco semplice;
  G         = t(gus-base) - t(solo): quanto costa mettere il motore dietro il guscio in Verilator (scheduler di
              Verilator, banco semplice in SV, chiamate DPI), tetto alto del costo del guscio.
Velocità su lr10 (stessa formula di testbench-clienti/velocita.py, rel(1, banco, rt), banco a ogni ciclo):
  rel = (T_VER + B) / (T_NOI + B + RT), e con il guscio sul lato nostro (T_VER + B) / (T_NOI + B + G + RT).
  T_VER = 1/9,27 kHz (RIPORTATO, Parendi), T_NOI = 1/27,8 kHz (STIMATO, traguardo del piano), RT 0/2/10 us
  (STIMATO). B e G sono MISURATI su PicoRV32: per lr10 sono una STIMA (un banco UVM di un SoC ha più agenti).
Rifatto in analisi.awk (secondo modo: altro programma, mediane invece delle medie), anche gli "altri conti".
Uso: python3 -I analisi.py misure.csv
"""
import csv
import statistics
import sys

T_VER = 1e6 / 9270
T_NOI = 1e6 / 27800
IMPRONTA = '68aff4b0567ced7e'       # chip in Verilator, uguale in pico_pkg.sv e tb_base.sv


def main():
    righe = list(csv.DictReader(open(sys.argv[1])))
    # ogni corsa: esito OK, i cicli della fase 1 e l'impronta del chip in Verilator; e tutte la stessa impronta
    # (il secondo controllo non dipende dal valore scritto qui)
    male = [r for r in righe if r['esito'] != 'OK' or r['cicli'] != '621533' or r['impronta'] != IMPRONTA]
    if male or len({r['impronta'] for r in righe}) != 1:
        raise SystemExit(f'corse non valide: {male}')
    print(f'{len(righe)} corse valide, tutte con impronta {IMPRONTA}')
    t = {}
    for v in sorted({r['variante'] for r in righe}):
        xs = [float(r['secondi']) / 621533 * 1e6 for r in righe if r['variante'] == v]
        t[v] = statistics.mean(xs)
        print(f'{v:10s} n={len(xs)} media {t[v]:8.3f} us/ciclo  min {min(xs):8.3f}  max {max(xs):8.3f}  '
              f'(dev. std {statistics.stdev(xs) if len(xs) > 1 else 0:.3f})')
    G = t['gus-base'] - t['solo']
    print(f'G guscio (tetto alto) = gus-base - solo = {G:.3f} us/ciclo')
    for u in ('uvm17', 'uvm20'):
        b1 = t[f'rtl-{u}'] - t['rtl-base']
        b2 = t[f'gus-{u}'] - t['gus-base']
        print(f'B {u}: modo 1 (chip in Verilator) {b1:.3f} us/ciclo, modo 2 (chip dietro il guscio) {b2:.3f} us/ciclo')
        for nome, B in (('modo 1', b1), ('modo 2', b2)):
            s = B / (T_VER + B)
            r = [(T_VER + B) / (T_NOI + B + rt) for rt in (0, 2, 10)]
            rg = [(T_VER + B) / (T_NOI + B + G + rt) for rt in (0, 2, 10)]
            print(f'  lr10 {u} {nome}: quota del banco nel tempo di Verilator {s:.1%}; velocità RT 0/2/10 us: '
                  + ' / '.join(f'{x:.2f}' for x in r) + '; con G sul lato nostro: ' + ' / '.join(f'{x:.2f}' for x in rg))
    # altri conti citati in RISULTATI.md (revisione gstack giro 2, rilievo 3: ogni conto da un programma)
    print('altri conti della relazione:')
    for v in sorted(t):
        xs = [float(r['secondi']) for r in righe if r['variante'] == v]
        print(f'  scarto max-min {v}: {100 * (max(xs) - min(xs)) / statistics.mean(xs):.1f}% della media')
    for u in ('uvm17', 'uvm20'):
        d = (t[f'gus-{u}'] - t['gus-base']) - (t[f'rtl-{u}'] - t['rtl-base'])
        print(f'  {u}: modo 2 meno modo 1 = {d:.2f} us')
    print(f'  modello C++ da solo contro Verilator semplice: {t["solo"] / t["rtl-base"]:.1f} volte più lento')
    bs = [t[f'{m}-{u}'] - t[f'{m}-base'] for u in ('uvm17', 'uvm20') for m in ('rtl', 'gus')]
    tutte = [(T_VER + B) / (T_NOI + B + g + rt) for B in bs for g in (0, G) for rt in (0, 2, 10)]
    fino2 = [(T_VER + B) / (T_NOI + B + g + rt) for B in bs for g in (0, G) for rt in (0, 2)]
    print(f'  B da {min(bs):.2f} a {max(bs):.2f} us; velocità da {min(tutte):.2f} a {max(tutte):.2f} '
          f'(RT fino a 2 us: {min(fino2):.2f}-{max(fino2):.2f}); perdita rispetto a 3x: '
          f'{1 - max(tutte) / 3:.0%}-{1 - min(tutte) / 3:.0%}')
    b20, b50 = 0.2 / 0.8 * T_VER, T_VER
    print(f'  banco per la quota 20% ({b20:.2f} us): {b20 / max(bs):.2f}-{b20 / min(bs):.2f} volte questo; per il 50% '
          f'({b50:.2f} us): {b50 / max(bs):.2f}-{b50 / min(bs):.2f} volte')
    B30 = 1.3 * max(bs)
    print(f'  banco più caro del 30% ({B30:.2f} us), RT 0: {(T_VER + B30) / (T_NOI + B30):.2f}')
    for u in ('uvm17', 'uvm20'):
        B = t[f'rtl-{u}']
        print(f'  {u} con il banco semplice dentro B (B = t(rtl-{u}) = {B:.3f} us), RT 0: {(T_VER + B) / (T_NOI + B):.2f}')
    mix = [(T_VER + t[f'rtl-{u}'] - t['rtl-base']) / (T_NOI + t[f'gus-{u}'] - t['gus-base'] + g + rt)
           for u in ('uvm17', 'uvm20') for g in (0, G) for rt in (0, 2, 10)]
    print(f'  modo 1 sul lato Verilator e modo 2 sul lato nostro: {min(mix):.2f}-{max(mix):.2f}')


if __name__ == '__main__':
    main()
