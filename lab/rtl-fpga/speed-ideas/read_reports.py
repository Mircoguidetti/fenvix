"""The reports of compiler v4 (NAME.rapporto.json). Without options: one line per FPGA. With --short: only the lines that read_reports.awk
and read_reports.jq rebuild (the first from the log, the second from the report with another
tool), in the same words, so that the two can be compared with diff.
Usage: python3 read_reports.py [--short] NAME.rapporto.json [...]"""
import json
import statistics
import sys

short = '--short' in sys.argv
for name in [a for a in sys.argv[1:] if a != '--short']:
    d = json.load(open(name))
    rows = sorted(d['scelti'], key=lambda c: c['p'])
    assert [c['istruzioni'] for c in rows] == [d['conti'][str(c['p'])]['istruzioni'] for c in rows], 'the two counts of the report differ'
    ins = [c['istruzioni'] for c in rows]
    mean = sum(ins) / len(ins)
    own, urgent = {}, {}
    for c in d['candidati']:
        if 'vcpl' in c and not c.get('exchange'):
            own[c['p']] = min(own.get(c['p'], 10 ** 9), c['vcpl'])
            urgent[c['p']] = c['urgenti']
    alone = [own[i] for i in sorted(own)]
    exchanged = d.get('batches', {}).get('exchange', 0) > 0
    title = name.split('/')[-1].replace('.rapporto.json', '')
    if short:
        print(title)
        print(f'instructions {sum(ins)}')
        if exchanged:
            print(f'exchange {d["batches"]["exchange"]}, period {d["batches"]["period"]}')
        print(f'cycle {d["vcpl"]}, per FPGA: {" ".join(str(c["vcpl"]) for c in rows)}')
        print(f'calculation alone, best seed of each FPGA: {" ".join(map(str, alone))}, slowest {max(alone)}, median {statistics.median(alone):g}')
        print(f'most urgent instructions in one FPGA: {max(urgent.values())}')
        if exchanged:
            print(f'last sends of the chosen schedules: {" ".join(str(c["ultimo_xsend"]) for c in rows)}, from {min(c["ultimo_xsend"] for c in rows)} to {max(c["ultimo_xsend"] for c in rows)}')
            early = [c for c in d['candidati'] if c.get('exchange') and 'vcpl' in c]
            print('period of each seed alone: ' + '; '.join(f'seed {k} latest send {max(c["ultimo_xsend"] for c in early if c["seme"] == k)} period '
                                                          f'{max(c["period"] for c in early if c["seme"] == k)}' for k in sorted({c['seme'] for c in early})))
        continue
    print(f'{title}: L {d["opzioni"]["L"]}, cycle {d["vcpl"]}, instructions {sum(ins)}, mean {mean:.0f}, fullest {max(ins)} = mean x {max(ins) / mean:.3f}, '
          f'longest program {max(c["programma"] for c in rows)}, km1 {d["fronte"]["km1_fpga"]:.0f}, words read {d["fronte"]["lette"]}')
    for c in rows:
        print(f'  FPGA {c["p"]}|seed {c["seme"]}|instructions {c["istruzioni"]}|program {c["programma"]}|cycle {c["vcpl"]}|last send {c["ultimo_xsend"]}|urgent {c["urgenti"]}')
    if exchanged:
        b = d['batches']
        print(f'  exchange {b["exchange"]}: period {b["period"]}, per FPGA {[b["period_per_fpga"][str(i)] for i in range(len(rows))]}, last sends {[b["cuts"][str(i)][-1] for i in range(len(rows))]}')
    print(f'  calculation alone, best seed of each FPGA: {alone}, slowest {max(alone)}, median {statistics.median(alone):g}; cycles per instruction per core '
          f'{min(a * 324 / i for a, i in zip(alone, ins)):.3f}-{max(a * 324 / i for a, i in zip(alone, ins)):.3f}')
