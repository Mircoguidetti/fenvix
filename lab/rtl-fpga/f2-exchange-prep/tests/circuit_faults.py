#!/usr/bin/env python3
"""Does the replay pass an FPGA that is wrong? Every fault of the lists of the core (core-v4/guasti4.py) and of the exchange
(scambio-pcim/faults.py: the three modules), and OURS, is put in the real circuit, one at a time. For each one, program after program until one shows it:
  seen      replay_many stops it, with at least one FPGA in the place of the real one;
  MISSED    it does not, and yet the same program goes wrong when all the FPGAs are simulated with that fault;
  harmless  it does not, and the program goes right with all the FPGAs too: this program cannot show it.
A fault is seen if one of the programs shows it: whoever tries a real FPGA replays all of them, with the FPGA in every place. If no program shows it and one
goes wrong with it, it is a HOLE. If no program goes wrong either, the reason must be in not_shown.txt: a fault without one is UNDECLARED, and one that is there but is seen is STALE. `harmless` with small programs says little: --sizes fails if they do not reach WANTED, what the big circuits and the contract ask. The referee of the simulated bus says nothing here: on a real machine there is none.
Usage: circuit_faults.py [--sizes] [--all: every program, also after one that shows it] [--part 0/1] [--processes 2] [words of a name ...]      not 0 if there is a hole or a fault without a reason. 1-30 minutes for each fault: it runs on GitHub"""
import argparse
import concurrent.futures
import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import record_replay as rr  # noqa: E402

PROGRAMS = [('early', 0, 2), ('dense', 22, 2), ('dense', 32, 3), ('dense', 2, 3), ('dense', 4, 8), ('long', 0, 2), ('stop', 0, 2), ('pauses', 0, 2), ('many', 0, 8), ('dense', 14, 8), ('code', 0, 2), ('host', 0, 8), ('dense', 0, 2),
            *((k, 0, 2) for k in rr.programs.OURS if k.startswith('l-'))]
# {size: (what at least one program reaches, why)}; 8 FPGAs must also run on: RUNS_ON Vcycles
WANTED = {'fpgas': (8, 'the most of the contract'), 'vcycles': (257, 'a counter of 8 bits is not enough'), 'period': (65535, 'the most of the circuit'),
          'lines': (255, 'the most of the contract'), 'copies': (4, 'the most of the circuit'),
          'delivery': (1025, 'steps; the big circuits have 336-2,666'), 'collection': (2049, 'steps; the big circuits have 547-3,685'), 'stopped_after': (257, 'Vcycles, by the stop lot'), 'by_number': (257, 'Vcycles, by the number asked for: another counter'),
          'words': (2049, 'of the program of a core, beyond which bit 11 of its length is 1'), 'lots': (513, 'in the table, beyond which bit 9 of the lot number is 1'),
          'lines_in': (1020, 'the memory of the lines that come has 1,024'), 'lines_out': (1020, 'the same for those that go'),
          'received': (64, 'the most of the circuit'), 'sent': (64, 'the same')}
RUNS_ON = 20                                   # which bits of the registers the programs do not test is written by stuck.py
VCYCLES, TRIALS, BUSES = 30, 24, 6
ROUNDS = {k: 2 for k in ('l-code', 'l-index', 'l-period')}          # they try a core: they exchange one lot that nobody reads, and the trials would all be the same
CORE, EXCHANGE = os.path.join(rr.real_cores.CORE, 'rtl'), rr.real_cores.RTL
STEPS, COLLECTS, DELIVERS, RECEIVES, SENDS = (os.path.join(CORE, 'fnx4_passo.sv'), os.path.join(CORE, 'fnx4_raccolta.sv'), os.path.join(CORE, 'fnx4_consegna.sv'), os.path.join(EXCHANGE, 'fnxs_receive.sv'), os.path.join(EXCHANGE, 'fnxs_send.sv'))
OURS = {                                       # those that the reviews have added
    'ours, bit 11 of the length of the program stuck at 0': (os.path.join(CORE, 'fnx4_core.sv'), 'plen <= h_wd[PB:0];', "plen <= h_wd[PB:0] & (PB+1)'(~(1 << 11));"),
    'ours, bit 9 of the lot number stuck at 0': (COLLECTS, 'tx_lotto <= h2_lotto;', "tx_lotto <= h2_lotto & 16'hFDFF;"),
    'ours, agenda: 12 bits of the cycle': (STEPS, 'voce[15:0] == t;', "{4'b0, voce[11:0]} == t;"),
    'ours, 8 bits of the Vcycles of the run': (STEPS, 'n_corsa <= n_corsa + 1;', "n_corsa <= {24'd0, 8'(n_corsa + 1)};"),
    **{f'ours, delivery: {b} bits of the line': (DELIVERS, "HB'(i_riga)] <=", f"HB'(i_riga[{b - 1}:0])] <=") for b in (4, 5)},
    **{f'ours, collection: {b} bits of the line': (COLLECTS, 'p_riga = pu[29:22]', f"p_riga = {{{8 - b}'b0, pu[{21 + b}:22]}}") for b in (4, 5)},
    **{f'ours, state lots from {n} on not waited for': (STEPS, '|| (pronti[lv] != 0);', f"|| (pronti[lv] != 0) || (!e_ingresso && 32'(lv) >= {n});") for n in (8, 32)},
    **{f'ours, credits of the lots from {n} on ignored': (STEPS, 'occupati[lv] < q_max;', f"occupati[lv] < q_max || 32'(lv) >= {n};") for n in (8, 32)},
    'ours, only 8 bits of the CRC compared': (RECEIVES, 'crc_advance(m_s) == m_u;', "((crc_advance(m_s) ^ m_u) & 32'hFF) == 0;"),
    'ours, the CRC not looked at in a message of credits alone': (RECEIVES, 'crc_advance(m_s) == m_u;', '(m_n == 0 || crc_advance(m_s) == m_u);'),
    'ours, 8 bits of the Vcycle in a lot': (COLLECTS, 'tx_k <= h2_k', "tx_k <= {24'd0, h2_k[7:0]}"),
    'ours, 7 bits of the line in the memory of the delivery': (DELIVERS, "m[w_base[i_l] + HB'(i_riga)] <=", "m[HB'(7'(w_base[i_l] + HB'(i_riga)))] <=", "<= m[riga_a];", "<= m[HB'(riga_a[6:0])];"),
    'ours, 8 bits of the line in the memory of the collection': (COLLECTS, "m[b_ind] <=", "m[HB'(b_ind[7:0])] <=", "<= m[m_ra];", "<= m[HB'(m_ra[7:0])];"),
    'ours, 8 bits of the steps of a lot': (DELIVERS, "restano <= (s_passi == 0) ? 16'd1 : s_passi;", "restano <= (s_passi == 0) ? 16'd1 : {8'd0, s_passi[7:0]};"),
    'ours, 16 bits of the position in the ring': (SENDS, "tail[t_p] <= tail[t_p] + 24'(t_lines);", "tail[t_p] <= {8'd0, 16'(tail[t_p] + 24'(t_lines))};"),
}


def module(path):
    spec = importlib.util.spec_from_file_location('list_of_' + os.path.basename(path)[:-3], path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def all_faults():
    """{name: (file, old, new, old, new ...)}"""
    core, exchange = module(os.path.join(rr.real_cores.CORE, 'guasti4.py')), module(os.path.join(rr.real_cores.ROOT, 'faults.py'))
    out = {'core, ' + k: (os.path.join(CORE, f), a, b) for k, (f, a, b) in core.GUASTI.items()}
    out.update({'exchange, ' + g[3]: (os.path.join(EXCHANGE, os.path.basename(g[0])), g[1], g[2], *g[4:]) for g in exchange.G if g[0] in (exchange.M, exchange.R, exchange.S)})
    return {**out, **OURS}


def not_shown():
    """{fault: why no program shows it}"""
    out, why = {}, ''
    for x in open(os.path.join(HERE, 'not_shown.txt'), encoding='utf-8').read().splitlines():
        if x.startswith('['):
            why = x[1:x.index(']')]
        elif x and x[0] != '#':
            out[x] = why
    unknown = [x for x in out if x not in all_faults()]
    if unknown:
        raise SystemExit(f'not_shown.txt: no fault has these names: {unknown}')
    return out


def replayed(name, i):
    """for program i: how many times it is stopped, and the first reason"""
    rr.BROKEN[name] = all_faults()[name]
    for kind, seed, n in PROGRAMS[i:i + 1]:
        with tempfile.TemporaryDirectory() as d:
            rec, seen, why = rr.Recorded(d, kind, seed, n, VCYCLES), 0, ''
            for real in rec.busy:
                for every in (1, 200):
                    p = rr.Replay(rec, real, 100 * seed + 2 * real + (every > 1), every=every, broken=name, turn_on=False)
                    p.how('no referee', 0, 0, 1)
                    try:
                        p.start()
                        rounds, e = p.many(ROUNDS.get(kind, TRIALS), 65527 if every == 1 else 32759)           # over the turn of the 16 bits of the run number, and over its half
                    except rr.Difference as x:
                        rounds, e = 0, str(x)
                    seen += rounds < ROUNDS.get(kind, TRIALS)
                    why = why or e
            print(f'R|{seen}|{2 * len(rec.busy)}|{" ".join(why.split())[:160]}', flush=True)


def whole(i):
    """for program i, all the FPGAs simulated (FNX4_RTL and FNXS_RTL say with which circuit): how many times it goes wrong"""
    for kind, seed, n in PROGRAMS[i:i + 1]:
        bad, why = 0, ''
        for bus in range(BUSES):
            with tempfile.TemporaryDirectory() as d:
                try:
                    rr.Recorded(d, kind, seed, n, VCYCLES, bus=bus)
                except Exception as x:         # a difference from the model, a run that does not end, a rule of the bus broken
                    bad, why = bad + 1, why or f'{type(x).__name__}: {x}'
        print(f'R|{bad}|{BUSES}|{" ".join(why.split())[:160]}', flush=True)


def sizes():
    """what the programs reach, against WANTED"""
    all_of = []
    for kind, seed, n in PROGRAMS:
        with tempfile.TemporaryDirectory() as d:
            all_of.append(rr.Recorded(d, kind, seed, n, VCYCLES).sizes)
        print(f'{kind} {seed} {n}: ' + ', '.join(f'{k} {v}' for k, v in all_of[-1].items()), flush=True)
    short = [f'{k}: {max(x[k] for x in all_of)}, wanted {least} ({why})' for k, (least, why) in WANTED.items() if max(x[k] for x in all_of) < least]
    if not any(x['fpgas'] == 8 and x['vcycles'] >= RUNS_ON for x in all_of):
        short.append(f'no program of 8 FPGAs runs for {RUNS_ON} Vcycles')
    print('\n'.join(short) or 'the programs reach every size wanted')
    return bool(short)


def child(what, name, env, build, every):
    """one process for each program: a circuit that breaks the rules of the bus can end the simulation itself, and that is not an answer of the replay"""
    out = []
    for i, program in enumerate(PROGRAMS):
        r = subprocess.run([sys.executable, os.path.abspath(__file__), '--' + what, name, str(i)], capture_output=True, text=True, timeout=3000,
                           env=dict(os.environ, **env, F2X_SILENT='1', F2X_BUILD=os.path.join(build, 'f2x'), FNXS_BUILD=os.path.join(build, 'fnxs')))
        line = next((x.split('|', 3) for x in r.stdout.splitlines() if x.startswith('R|')), None)
        if line:
            out.append((int(line[1]), int(line[2]), line[3]))
        elif r.returncode < 0:
            out.append((0, 1, 'the simulation ends') if what == 'replayed' else (1, 1, 'the simulation ends'))
        else:
            raise SystemExit(f'{name}, {what} {program}: exit code {r.returncode} {r.stdout[-500:]} {r.stderr[-3000:]}')
        if out[-1][0] and not every:
            break
    return out


def one(name, every=False):
    reason = not_shown().get(name)
    t0, out, missed = time.time(), [], False
    with tempfile.TemporaryDirectory(prefix='circuit-') as d:
        replay, full = child('replayed', name, {}, os.path.join(d, 'replay'), every), None
        if not any(seen for seen, _of, _why in replay) or every and not all(seen for seen, _of, _why in replay):
            path, *change = all_faults()[name]
            for folder in (CORE, EXCHANGE):
                shutil.copytree(folder, os.path.join(d, os.path.basename(os.path.dirname(folder))))
            copies = [os.path.join(d, os.path.basename(os.path.dirname(folder))) for folder in (CORE, EXCHANGE)]
            to = os.path.join(copies[os.path.dirname(path) == EXCHANGE], os.path.basename(path))
            open(to, 'w').write(rr.patches.patched(path, list(zip(change[::2], change[1::2]))))
            full = child('whole', name, {'FNX4_RTL': copies[0], 'FNXS_RTL': copies[1]}, os.path.join(d, 'whole'), every)
        for i, (kind, seed, n) in enumerate(PROGRAMS):
            if i >= len(replay) or full and i >= len(full):
                break
            seen, of, why = replay[i]
            if seen:
                out.append(f'{kind} {seed} {n}: seen {seen}/{of}')
            elif full and full[i][0]:
                missed = True
                out.append(f'{kind} {seed} {n}: MISSED, wrong {full[i][0]}/{full[i][1]} with all the FPGAs ({full[i][2]})')
            else:
                out.append(f'{kind} {seed} {n}: harmless' if full else f'{kind} {seed} {n}: not seen')
        why = next((w for seen, _of, w in replay if seen), '')
    word = ('seen    ' if not reason else 'STALE    ') if any(r[0] for r in replay) else 'HOLE    ' if missed else f'harmless ({reason})' if reason else 'UNDECLARED'
    return word, f'{word} {name} | {"; ".join(out)} | {why[:120]} | {time.time() - t0:.0f} s'


def main():
    if sys.argv[1:2] == ['--replayed']:
        return replayed(sys.argv[2], int(sys.argv[3]))
    if sys.argv[1:2] == ['--sizes']:
        return sizes()
    if sys.argv[1:2] == ['--whole']:
        return whole(int(sys.argv[3]))
    p = argparse.ArgumentParser()
    p.add_argument('--all', action='store_true')
    p.add_argument('--part', default='0/1')
    p.add_argument('--processes', type=int, default=2)
    p.add_argument('words', nargs='*')
    a = p.parse_args()
    i, n = map(int, a.part.split('/'))
    every = [x for x in all_faults() if not a.words or any(w in x for w in a.words)]
    names = every[i::n]
    if not names:
        raise SystemExit(f'no fault has these words in its name: {a.words}' if a.words else f'nothing in part {a.part}')
    count, missed = {}, 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for word, line in pool.map(lambda x: one(x, a.all), names):
            count[word.strip()] = count.get(word.strip(), 0) + 1
            missed += 'MISSED' in line
            print(line, flush=True)
    # parts of lists that are not equally long are not parts of one list: a fault put in the middle moves all those after it
    print(f'{len(names)} faults of {len(every)}, part {a.part}: ' + ', '.join(f'{v} {k}' for k, v in sorted(count.items())) + f'; missed by some program: {missed}')
    return bool({'HOLE', 'UNDECLARED', 'STALE'} & set(count))


if __name__ == '__main__':
    raise SystemExit(main())
