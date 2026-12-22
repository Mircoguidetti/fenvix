"""Misura con N agenti: dal tempo per ciclo (misure_agenti.csv di misura_agenti.sh) al costo del banco UVM per ciclo
con N agenti e alla velocità su lr10.

Cosa si conta (tutto per ciclo del chip `multi` con N copie di PicoRV32, su questa macchina, un thread):
  t(N, v)   = media dei secondi di orologio della variante v con N copie / 621.533 cicli, MISURATO;
  B(N)      = costo del banco UVM con N agenti per ciclo, in due modi:
              (1) t(N, rtl-uvmXX) - t(N, rtl-base)   chip in Verilator, banco UVM contro N banchi semplici;
              (2) t(N, gus-uvmXX) - t(N, gus-base)   chip dietro il guscio, stesso confronto;
  b         = costo di un agente in più: pendenza della retta dei minimi quadrati di B(N) su N (modo 1 e modo 2).
Velocità su lr10 con un banco UVM di N agenti (formula di testbench-clienti/velocita.py, rel(1, banco, rt), banco a
ogni ciclo): rel = (T_VER + B) / (T_NOI + B + RT); T_VER = 1/9,27 kHz (RIPORTATO, Parendi), T_NOI = 1/27,8 kHz
(STIMATO), RT 0/2/10 us (STIMATO). B(N) è MISURATO su PicoRV32 con N agenti uguali; per lr10 è una STIMA.
Rifatto in analisi_agenti.awk (secondo modo: altro programma, mediane invece delle medie, pendenza fra N = 1 e N = 8
invece dei minimi quadrati).
Uso: python3 -I analisi_agenti.py misure_agenti.csv
"""
import csv
import statistics
import sys

T_VER = 1e6 / 9270
T_NOI = 1e6 / 27800
CICLI = 621533
UNA = 0x68aff4b0567ced7e            # impronta di una copia (chip in Verilator, pico_pkg.sv e tb_base.sv di G0)
VARIANTI = ('rtl-base', 'rtl-uvm17', 'rtl-uvm20', 'gus-base', 'gus-uvm17', 'gus-uvm20')


def attesa(n):
    """impronta delle N impronte di copia in fila (FNV-1a a 64 bit, byte basso prima), come multi_pkg e tb_base_N"""
    h = 0xcbf29ce484222325
    for _ in range(n):
        for b in range(8):
            h ^= (UNA >> (8 * b)) & 0xff
            h = (h * 0x100000001b3) & (2 ** 64 - 1)
    return f'{h:016x}'


def pendenza(xs, ys):
    mx, my = statistics.mean(xs), statistics.mean(ys)
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    return my - b * mx, b


def main():
    righe = list(csv.DictReader(open(sys.argv[1])))
    male = [r for r in righe if r['esito'] != 'OK' or r['cicli'] != str(CICLI) or r['impronta'] != attesa(int(r['agenti']))]
    if male:
        raise SystemExit(f'corse non valide: {male}')
    nn = sorted({int(r['agenti']) for r in righe})
    mancano = [(n, v) for n in nn for v in VARIANTI if not any(int(r['agenti']) == n and r['variante'] == v for r in righe)]
    if mancano:
        raise SystemExit(f'varianti mancanti: {mancano}')
    print(f'{len(righe)} corse valide (esito OK, {CICLI} cicli, impronta attesa per ogni N); N = {nn}')
    t = {}
    for n in nn:
        for v in VARIANTI:
            xs = [float(r['secondi']) / CICLI * 1e6 for r in righe if int(r['agenti']) == n and r['variante'] == v]
            t[n, v] = statistics.mean(xs)
            print(f'N={n} {v:10s} n={len(xs)} media {t[n, v]:9.3f} us/ciclo  min {min(xs):9.3f}  max {max(xs):9.3f}')
    for u in ('uvm17', 'uvm20'):
        print(f'== {u}')
        for m, nome in (('rtl', 'modo 1'), ('gus', 'modo 2')):
            bs = [t[n, f'{m}-{u}'] - t[n, f'{m}-base'] for n in nn]
            a, b = pendenza(nn, bs)
            print(f'  {nome}: B(N) = ' + ', '.join(f'N={n} {x:.2f}' for n, x in zip(nn, bs))
                  + f' us; retta B = {a:.2f} + {b:.2f}*N us; per agente B(N)/N = '
                  + ', '.join(f'{x / n:.2f}' for n, x in zip(nn, bs)))
        for n in nn:
            b1 = t[n, f'rtl-{u}'] - t[n, 'rtl-base']
            b2 = t[n, f'gus-{u}'] - t[n, 'gus-base']
            r = [(T_VER + B) / (T_NOI + B + rt) for B in (b1, b2) for rt in (0, 2, 10)]
            s = [B / (T_VER + B) for B in (b1, b2)]
            print(f'  lr10 N={n}: quota del banco {min(s):.1%}-{max(s):.1%}; velocità (modi 1 e 2, RT 0/2/10 us) '
                  f'da {min(r):.2f} a {max(r):.2f}')
    print('altri conti della relazione:')
    b20, b50 = 0.2 / 0.8 * T_VER, T_VER
    for u in ('uvm17', 'uvm20'):
        for m in ('rtl', 'gus'):
            a, b = pendenza(nn, [t[n, f'{m}-{u}'] - t[n, f'{m}-base'] for n in nn])
            print(f'  {u} {m}: agenti per la quota 20% ({b20:.2f} us) {(b20 - a) / b:.1f}, per il 50% ({b50:.2f} us) '
                  f'{(b50 - a) / b:.1f} (dalla retta)')
    for u in ('uvm17', 'uvm20'):
        d = [(t[n, f'gus-{u}'] - t[n, 'gus-base']) - (t[n, f'rtl-{u}'] - t[n, 'rtl-base']) for n in nn]
        print(f'  {u}: modo 2 meno modo 1 = ' + ', '.join(f'N={n} {x:.2f}' for n, x in zip(nn, d)) + ' us')
    for u in ('uvm17', 'uvm20'):
        for n in nn:
            b1 = t[n, f'rtl-{u}'] - t[n, 'rtl-base']
            b2 = t[n, f'gus-{u}'] - t[n, 'gus-base']
            r = [(T_VER + b1) / (T_NOI + b2 + rt) for rt in (0, 2, 10)]
            print(f'  {u} N={n}: caso meno favorevole (modo 1 dal lato di Verilator, modo 2 dal nostro), RT 0/2/10 us: '
                  + ' / '.join(f'{x:.2f}' for x in r))
    # differenze a coppie (revisione esterna del giro 2): la macchina cambia velocità nel tempo, quindi ogni corsa UVM
    # dietro il guscio si confronta con la corsa gus-base della stessa ripetizione (corse una dopo l'altra)
    for n in nn:
        for u in ('uvm17', 'uvm20'):
            base = {r['ripetizione']: float(r['secondi']) for r in righe if int(r['agenti']) == n and r['variante'] == 'gus-base'}
            ds = sorted((float(r['secondi']) - base[r['ripetizione']]) / CICLI * 1e6 for r in righe
                        if int(r['agenti']) == n and r['variante'] == f'gus-{u}' and r['ripetizione'] in base)
            if ds:
                print(f'  N={n} {u}: modo 2 a coppie, B per ripetizione da {ds[0]:.2f} a {ds[-1]:.2f} us, mediana '
                      f'{statistics.median(ds):.2f} us ({len(ds)} coppie)')
    # modo 3 (giro 2): guscio senza motore sulla CPU, uscite rilette da un file (varianti rip-*), dove misurate
    for n in nn:
        v = {x: [float(r['secondi']) / CICLI * 1e6 for r in righe if int(r['agenti']) == n and r['variante'] == x]
             for x in ('rip-base', 'rip-uvm17', 'rip-uvm20')}
        if all(v.values()):
            for u in ('uvm17', 'uvm20'):
                b3 = statistics.median(v[f'rip-{u}']) - statistics.median(v['rip-base'])
                b1 = statistics.median([float(r['secondi']) / CICLI * 1e6 for r in righe if int(r['agenti']) == n
                                        and r['variante'] == f'rtl-{u}']) - statistics.median(
                    [float(r['secondi']) / CICLI * 1e6 for r in righe if int(r['agenti']) == n and r['variante'] == 'rtl-base'])
                print(f'  N={n} {u}: modo 3 (mediane, {len(v[f"rip-{u}"])} corse) B = {b3:.2f} us; modo 1 (mediane) '
                      f'{b1:.2f} us; rip-base {statistics.median(v["rip-base"]):.3f} us/ciclo; velocità lr10 con il modo 3, '
                      f'RT 0/2/10 us: ' + ' / '.join(f'{(T_VER + b1) / (T_NOI + b3 + rt):.2f}' for rt in (0, 2, 10)))
    print(f'  quota 50% (B = T_VER): velocità RT 0 {2 * T_VER / (T_NOI + T_VER):.2f}, RT 10 '
          f'{2 * T_VER / (T_NOI + T_VER + 10):.2f}')
    for n in nn:
        print(f'  N={n}: chip in Verilator con il banco semplice {t[n, "rtl-base"]:.3f} us, dietro il guscio '
              f'{t[n, "gus-base"]:.3f} us ({t[n, "gus-base"] / t[n, "rtl-base"]:.1f} volte)')


if __name__ == '__main__':
    main()
