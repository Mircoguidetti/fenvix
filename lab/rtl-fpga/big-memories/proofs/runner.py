"""Proof 3 for lr10-program/run_model.cpp, which includes the C++ model and looks into the memories by itself.

    python3 -I runner.py TREE WORK

A circuit with the ports that the runner wants (reset, load_en, load_addr, load_data, test_done) and three memories: `data`, 40,000 x 64 bits (8 pieces), written everywhere by
the load; `top`, as large, in which only the highest word of the last entries changes; `never`, as large, in which nothing changes. The outputs at every cycle and the
memories at the end must be those of the interpreter of phase 1, with both engines, in one go and taken up again halfway; the runner must count 2 memories changed of 3."""
import json
import os
import random
import struct
import subprocess
import sys

TREE, WORK = (os.path.abspath(x) for x in sys.argv[1:3])
ROOT = os.path.join(TREE, 'lab', 'rtl-fpga')
sys.path.insert(0, os.path.join(ROOT, 'compilatore-v4'))
import percorsi  # noqa: E402,F401
import compila4 as C  # noqa: E402
import esporta  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import modello_rif as M  # noqa: E402

DEPTH, WORDS = 40000, 60


def circuit():
    f = fnx.Fnx()
    f.nome, f.clock = 'runner', 'clk'
    reset, en, addr, data = f.ingresso('reset', 1), f.ingresso('load_en', 1), f.ingresso('load_addr', 13), f.ingresso('load_data', 64)
    const = lambda w, v: f.op('const', w, [], [v])
    k, total = f.registro('k', 16, 0), f.registro('total', 64, 0)
    mem = {n: f.memoria(n, 64, DEPTH, n) for n in ('data', 'top', 'never')}
    place = f.op('add', 16, [f.op('mul', 16, [f.op('concat', 16, [const(3, 0), addr]), const(16, 5)]), const(16, 2)])      # from 2 to 40,957
    last = f.op('add', 16, [const(16, DEPTH - 200), f.op('concat', 16, [const(3, 0), addr])])                               # the first 200 words only, in the last bank
    f.scrivi(mem['data'], en, place, data)
    f.scrivi(mem['top'], f.op('and', 1, [en, f.op('ult', 1, [addr, const(13, 200)])]), last, f.op('concat', 64, [f.op('extract', 16, [data], [0]), const(48, 0)]))
    f.scrivi(mem['never'], f.op('and', 1, [en, f.op('eq', 1, [reset, const(1, 0)])]), place, data)      # there is no load without the reset
    read = f.op('add', 16, [f.op('mul', 16, [k, const(16, 5)]), const(16, 2)])                          # the same places, once the reset is over
    word = [f.op('memr', 64, [mem['data'], read]), f.op('memr', 64, [mem['top'], f.op('add', 16, [k, const(16, DEPTH - 200)])]), f.op('memr', 64, [mem['never'], read])]
    f.prossimo(k, f.op('mux', 16, [reset, const(16, 0), f.op('add', 16, [k, const(16, 1)])]))
    f.prossimo(total, f.op('xor', 64, [f.op('xor', 64, [f.op('add', 64, [total, word[0]]), word[1]]), word[2]]))
    done = f.registro('done', 1, 0)
    f.prossimo(done, f.op('eq', 1, [k, const(16, 200)]))
    f.uscita('test_done', done)
    f.uscita('total', total)
    return fnx.leggi_testo(f.testo())


def main():
    errors, r = [], random.Random(1)
    os.makedirs(WORK, exist_ok=True)
    at = lambda n: os.path.join(WORK, n)
    f = circuit()
    doc, prog, _i = C.compila(f, 1, C.Opzioni(6, 6, 1, (1,), (1,)), tieni_stato=True)
    if {n: len(x.get('pezzi', [])) for n, x in doc['memorie'].items()} != dict.fromkeys(('data', 'top', 'never'), 8):
        errors.append('the memories are not cut')
    M.scrivi_file(at('runner'), doc, prog, C.ISA.leggi_tabella())
    with open(at('runner.fnxm'), 'w', encoding='utf-8') as h:
        h.write(esporta.testo(M.Programma.da_file(at('runner'))))
    words = [0] * 8192
    for a in {*r.sample(range(200), WORDS), *r.sample(range(200, 8000), 100), 6553, 6554, 7999}:        # 6553 * 5 + 2 = 32,767 and 32,772: both sides of the boundary
        words[a] = r.getrandbits(64) | 1
    with open(at('words.hex'), 'w', encoding='utf-8') as h:
        h.write('\n'.join(f'{x:016x}' for x in words) + '\n')
    subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Werror', '-pthread', os.path.join(ROOT, 'lr10-program', 'run_model.cpp'), '-o', at('run_model')], check=True)
    # what the runner puts in (stimulus.h), given to the interpreter
    load, cycles = [(a, v) for a, v in enumerate(words) if v], 420
    i, want = interprete.Interprete(f, 'tabella'), []
    for k in range(cycles):
        a, v = load[k] if k < len(load) else (0, 0)
        i.imposta({'reset': int(k < len(load)), 'load_en': int(k < len(load)), 'load_addr': a, 'load_data': v})
        o = i.valuta()
        want.append(f'{k} {int(k < len(load))} ' + ' '.join(f'{o[n]:0{(w + 3) // 4}x}' for n, w in (('test_done', 1), ('total', 64))))
        i.fronte()
        if len(want) > 5 and want[-5].split()[2] == '1':
            break
    memories = {d['nome']: list(i.M[k]) for k, d in f.mems.items()}
    layout = [('test_done', 1), ('total', 4)]
    for name, runs in {'reference': [['--engine', 'reference']], 'fast': [['--threads', '1']], 'fast, taken up again': [['--cycles', '150', '--save', at('half')], ['--resume', at('half')]]}.items():
        trace = at(f'trace-{name[:9].strip(", ")}-{len(runs)}')
        for more in runs:
            p = subprocess.run([at('run_model'), at('runner.fnxm'), at('words.hex'), *([] if '--cycles' in more else ['--cycles', str(cycles)]), '--trace', trace, '--state', at('state'), *more],
                               capture_output=True, text=True)
        if p.returncode:
            errors.append(f'{name}: code {p.returncode}: {p.stdout[-300:]}')
            continue
        with open(trace, encoding='utf-8') as h:
            got = h.read().strip().split('\n')
        head, got = got[0].split()[2:], got[1:]
        order = [head.index(n) for n, _w in layout]
        got = [' '.join(x.split()[:2] + [x.split()[2 + j] for j in order]) for x in got]
        if got != want:
            errors.append(f'{name}: {len(got)} cycles and {len(want)}, first different {next((x for x in zip(got, want) if x[0] != x[1]), None)}')
        with open(at('state'), 'rb') as h:
            state = h.read()
        tail = b''.join(struct.pack('<4H', *(v >> 16 * q & 0xFFFF for q in range(4))) for n in doc['memorie'] for v in memories[n])
        if not state.endswith(tail):
            errors.append(f'{name}: the memories at the end are not those of the interpreter')
        if 'reference' not in name and 'memories changed 2 of 3' not in p.stdout:
            errors.append(f'{name}: {p.stdout.strip().split(chr(10))[-1]}')
    print(json.dumps({'cycles': len(want), 'words loaded': len(load), 'errors': errors}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
