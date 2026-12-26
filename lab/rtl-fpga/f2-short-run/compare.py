#!/usr/bin/env python3
"""The second short run against that of December 21 (docs/rtl-fpga/f2-short-run/PIANO.md, section 4): 37 medians, each with its own room for change, decided
before the run from the numbers of that day. Then the time of the exchange with 8 FPGAs with the new numbers, for lr10 at 5.5 times Verilator.
  compare.py <lines of collect.sh> [kHz of Verilator on lr10]        compare.py --expected > expected.txt
Exit code 0: everything repeats. 1: something is different, or missing. Second way: compare.awk (the 37 numbers), otto.awk (the exchange)."""
import os
import re
import statistics
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
OLD = os.path.join(LAB, 'fase3a', 'risultati', 'corsa-21-12.txt')
DEV = os.path.join(LAB, 'fase3a', 'risultati', 'barriera-sviluppo-21-12.txt')
OTTO = os.path.join(LAB, 'fase3a', 'conto', 'otto.py')
LR10 = os.path.join(LAB, 'lr10-fnxir', 'risultati', 'compila-10x10-senza-morti-k320.txt')
KHZ = 19.96                                                                   # Verilator on lr10, measured: docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md (the paper of before said 9.27)
CLOCKS = (250, 229.9)


def read(name):
    """{measure: (median, min, p99)} of the calls that ended without errors, as otto.py does; the last good one wins. Only on the image of December 21
    (base 0x0): the reserve image of on_machine.sh, at base 0x1100, has another shell."""
    out, call = {}, None
    for line in open(name, errors='replace'):
        p = line[line.find('FNX|'):].strip().split('|') if 'FNX|' in line else []
        if len(p) < 3:
            continue
        kv = dict(x.split('=', 1) for x in p[2:] if '=' in x)
        if p[1] == 'INIZIO_MISURA':
            call = {} if kv.get('base') == '0x0' else None
        elif p[1] == 'FINE_MISURA':
            if call and p[2] == 'errori=0':
                out.update(call)
            call = None
        elif call is None:
            continue
        elif p[1] in ('M1', 'M2', 'M5', 'M6') and 'p50' in kv:
            call[f'{p[1]} {p[2]}'] = tuple(float(kv[k]) for k in ('p50', 'min', 'p99'))
        elif p[1] in ('M3', 'M4') and 'cicli' in kv:
            call[f'{p[1]} {p[2]} {p[3]}'] = (float(kv['cicli']), None, None)
        elif p[1] == 'M7':
            call.update({f'M7 {p[2]} {k[:-7]}': (float(v), None, None) for k, v in kv.items() if k.endswith('_p50_ns')})
        elif p[1] == 'M8':
            call['M8 pthread_barrier'] = (float(kv['ns_per_barriera']), None, None)
    return out


def bands():
    """{measure: (that day, lowest, highest)}"""
    old = read(OLD)
    m, lo, hi = old['M5 scheda_scrive_host_vede']
    lo, hi = lo / m, hi / m                                                   # M5: the only measure of the host clock over PCIe with a tail that is not wild
    pairs = [(old[k][0], old[k.replace('fisso', 'cresce')][0]) for k in old if k.endswith('indirizzo=fisso')]
    twice = max(max(a, b) / min(a, b) for a, b in pairs) - 1                  # the same measure, twice on that day
    dev = [float(x) for x in re.findall(r'tipo=pthread\|thread=4\|.*ns_per_barriera=(\d+)', open(DEV).read())]
    three = max(dev) / min(dev) - 1                                           # three runs of the same barrier on the development machine
    out = {}
    for k, (v, least, p99) in old.items():
        if k[:2] in ('M3', 'M4'):
            out[k] = (v, v * (1 - twice), v * (1 + twice))
        elif k[:2] == 'M8':
            out[k] = (v, v * (1 - three), v * (1 + three))
        elif k[:2] == 'M7':
            out[k] = (v, v * lo, v * hi)
        else:
            out[k] = (v, max(least, v * lo), min(p99, v * hi))
    return out


def exchange(name, khz):
    lines, ours = [], True                                                    # otto.py does not look at the image: only the calls of read() go to it
    for line in open(name, errors='replace'):
        if 'FNX|INIZIO_MISURA' in line:
            ours = '|base=0x0|' in line
        if ours or 'FNX|M' not in line:
            lines.append(line)
    with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
        f.writelines(lines)
        f.flush()
        r = subprocess.run([sys.executable, OTTO, f.name, '--matrice', LR10], capture_output=True, text=True)
    direct = re.search(r'^PCIM diretto: t_x\(8\) fra ([\d.]+) e ([\d.]+)', r.stdout, re.M)
    host = re.search(r"^con l'host \(BAR4, [\d.]+ GB/s, barriera attiva 1 µs\): t_x\(8\) fra ([\d.]+) e ([\d.]+)", r.stdout, re.M)
    cycles = re.search(r'VCPL (\d+)', r.stdout)
    if not direct or not cycles:
        return ['SCAMBIO CON 8 FPGA: NON CALCOLATO. ' + (r.stdout.strip().splitlines() or ['nessun numero'])[-1]]
    lo, hi, period = float(direct[1]), float(direct[2]), 1e3 / (5.5 * khz)
    out = [f'SCAMBIO CON 8 FPGA (stima, lr10 con 320 core del motore di oggi): strada diretta da {lo:.2f} a {hi:.2f} us']
    barrier = [float(x) for x in re.findall(r'^FNX\|BARRIERA\|tipo=attiva\|thread=8\|barriere=100000\|ns_per_barriera=(\d+)', open(name, errors='replace').read(), re.M)]
    if barrier:
        out.append(f'BARRIERA VELOCE, 8 thread: mediana {statistics.median(barrier) / 1000:.2f} us di {len(barrier)} corse (da {min(barrier) / 1000:.2f} a {max(barrier) / 1000:.2f})')
    else:
        out.append('BARRIERA VELOCE, 8 thread: NON MISURATA')
    for f in CLOCKS:
        room = period - int(cycles[1]) / f
        if room <= 0:
            out.append(f'  a {f} MHz, per 5,5 volte Verilator a {khz} kHz, un ciclo deve durare {period:.2f} us e il solo calcolo ne prende {int(cycles[1]) / f:.2f}: per lo scambio non resta tempo')
            continue
        t = f'  a {f} MHz, per 5,5 volte Verilator a {khz} kHz, restano {room:.2f} us: strada diretta {"ci sta" if hi <= room else "NON CI STA nel caso pesante" if lo <= room else "NON CI STA"}'
        if host:
            light, heavy = (room - (float(x) - 1) for x in host.groups())
            t += f'; strada con l\'host: barriera al massimo {light:.2f} (caso leggero) e {heavy:.2f} us (pesante)'
            if barrier:
                b = statistics.median(barrier) / 1000
                t += ': ' + ('basta' if b <= heavy else 'basta solo nel caso leggero' if b <= light else 'NON basta')
        else:
            t += "; strada con l'host: NON CALCOLATA"
        out.append(t)
    return out


def main():
    want = bands()
    if sys.argv[1:] == ['--expected']:
        print('# Written by compare.py --expected before the second run: what may change, from the numbers of December 21 (PIANO.md, section 4)')
        for k, (v, lo, hi) in want.items():
            print(f'{k}|{v:.0f}|{lo:.0f}|{hi:.0f}')
        return 0
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    new, inside, outside = read(sys.argv[1]), 0, []
    for k, (v, lo, hi) in want.items():
        n = new.get(k, (None,))[0]
        good = n is not None and round(lo) <= n <= round(hi)
        inside += good
        print(f'{k}|{v:.0f}|{lo:.0f}|{hi:.0f}|{"manca" if n is None else f"{n:.0f}"}|{"MANCA" if n is None else "ok" if good else "DIVERSO"}')
        if n is not None and not good:
            outside.append(k)
    there = sum(k in new for k in want)
    result = f'INCOMPLETO: {there} su {len(want)}' if there < len(want) else 'DIVERSI' if outside else 'SI RIPETONO'
    print(f'ESITO: {result}. Dentro {inside}, fuori {len(outside)}, mancanti {len(want) - there}' + (': ' + ', '.join(outside) if outside else ''))
    print('\n'.join(exchange(sys.argv[1], float(sys.argv[2]) if len(sys.argv) == 3 else KHZ)))
    return result != 'SI RIPETONO'


if __name__ == '__main__':
    raise SystemExit(main())
