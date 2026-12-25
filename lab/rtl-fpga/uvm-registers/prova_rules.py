"""U3: the rules that say which registers cannot be written (deposit_check.py), on the chips that the reviewers of the plan found
and on some more. For each one the list written here must come out; then, with the rule of the `full_case` taken away, the check
with random values must find the registers that random values can find (the second net), and the engine must stop the others.
Usage: venv/bin/python -I prova_rules.py WORK [picorv32.v]"""
import json
import os
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'g1-g2'))
import deposit_check as DC  # noqa: E402
import genera as G  # noqa: E402
import programma as PR  # noqa: E402

CASES = {'rules/key32.v': {'pre', 'sel'}, 'rules/below.v': None, 'rules/condition.v': {'good', 'm1', 'mode', 'sel'},
         'rules/labels.v': {'ka', 'kb', 'sel'}, 'rules/arm.v': {'err', 'ph', 'sel'}, 'rules/constants.v': {'sel'},
         'rules/first_value.v': {'sel', 'st'}, 'rules/shadow.sv': {'ph', 'q', 'sel', 'z'}, 'c1.v': {'mode', 'sel'}, 'dev.v': set()}
BLOCKING = {'t', 'k', 'm', 'a__b', 'esc.x', 'x[1]', 'u__1.t', 'arr[0].t', 'arr[1].t', 'g[0].w', 'g[1].w', 'g[0].l.t', 'g[1].l.t', 'work.acc'}
EARLY = {('early.v', 1): set(), ('early.v', 2): {'ptr'}, ('dev.v', 2): {'p'}}


def cannot(c, want):
    """the rule of the full_case"""
    chip, top = os.path.join(HERE, 'chips', c), os.path.basename(c).split('.')[0]
    f, _r, places = PR.fewest_kept(chip, top)
    names = {r['nome'] for r in f.regs.values()}
    got = DC.not_safe(f, DC.kept_cases(chip, top, places), {n.replace('/', '.'): n for n in names})
    return got == (names if want is None else want), f'{top}: cannot be written because of a full_case: {", ".join(sorted(got)) or "none"}'


def early(c, fpga, want, work):
    top = c[:-2]
    f = PR.fnx_da_verilog([os.path.join(HERE, 'chips', c)], top)
    p, _fnxm, _i = PR.prepara(f, os.path.join(work, f'{top}{fpga}'), top, F=fpga)
    got = DC.early_addresses(f, p)
    return got == want, (f'{top}, {fpga} FPGA: cannot be written because of a memory read one cycle before: '
                         f'{", ".join(sorted(got)) or "none"}')


def behind_an_index(c, want):
    """the registers that can push an index out of its memory: a warning at the first write"""
    top = os.path.basename(c).split('.')[0]
    f, report = PR.fnx_e_rapporto([os.path.join(HERE, 'chips', c)], top)
    memories, others = DC.indexes(f, [*report['avvisi'], *G.porte_da_verilog([os.path.join(HERE, 'chips', c)], top)[2]])
    got = {r: ' '.join(m) for r, m in memories.items()}, len(others)
    return got == want, f'{top}: a warning at the first write, for the index of a memory: {got[0]}, for the ones of a vector or an array: {got[1]}'


def from_file(work):
    """genera.py --fnx --backdoor: rule (b) and the order of the words need the converter, so it must stop"""
    chip, top = os.path.join(HERE, 'chips', 'rules', 'key32.v'), 'key32'
    f, report = PR.fnx_e_rapporto([chip], top)
    fnx, rep = os.path.join(work, 'key32.fnx'), os.path.join(work, 'key32.json')
    with open(fnx, 'w') as fh:
        fh.write(f.testo())
    with open(rep, 'w') as fh:
        json.dump(report, fh)
    base = [sys.executable, '-I', G.__file__, '--top', top, '--verilog', chip, '--fnx', fnx, '--backdoor', '--senza-confronto', '-o', os.path.join(work, 'fnx')]
    ok = True
    for more, say in (([], '--fnx-from firrtl'), (['--rapporto', rep], '--fnx-from firrtl'), (['--fnx-from', 'firrtl'], '--fnx-from firrtl'),
                      (['--rapporto', rep, '--fnx-from', 'firrtl'], 'attributi_case_tenuti')):
        r = subprocess.run([*base, *more], capture_output=True, text=True)
        ok = ok and r.returncode == 2 and say in r.stderr.split('error:')[-1]
    return ok, '--fnx with --backdoor: 4 ways stop with their message'


def with_equals(c, want):
    """the registers and memories that the chip writes with `=` at the edge"""
    got = DC.blocking(*DC._tree(os.path.join(HERE, 'chips', c), os.path.basename(c).split('.')[0]))
    return got == want, f'{c}: written with `=` at an edge: {", ".join(sorted(got)) or "none"}'


def without(c, found, work):
    """without the rule: what the check with random values finds alone"""
    chip, top = os.path.join(HERE, 'chips', c), os.path.basename(c).split('.')[0]
    f, _r, _p = PR.fewest_kept(chip, top)
    p, fnxm, _i = PR.prepara(f, os.path.join(work, top), top)
    rows, _report = DC.table(chip, top, f, p, fnxm, G._path, True, ())
    got = {x[0] for x in rows if x[-2] and 'then give different values' in x[-2]}
    return got == found, f'{top}, without the rule: the random check finds {", ".join(sorted(got)) or "none"}'


def main():
    work, wrong = os.path.abspath(sys.argv[1]), 0
    os.makedirs(work, exist_ok=True)
    pico = {} if len(sys.argv) < 3 else {os.path.abspath(sys.argv[2]): {'mem_wordsize'}}
    with ProcessPoolExecutor(4) as pool:
        jobs = [pool.submit(cannot, c, w) for c, w in {**pico, **CASES}.items()]
        jobs += [pool.submit(early, c, n, w, work) for (c, n), w in EARLY.items()]
        jobs += [pool.submit(behind_an_index, c, w) for c, w in (('rules/wide.v', ({'wp': 'm', 'np': 'n'}, 0)), ('rules/vector.sv', ({}, 3)),
                                                                    ('dev.v', ({'p': 'm'}, 0)), ('c1.v', ({}, 0)))]
        jobs += [pool.submit(with_equals, c, w) for c, w in (('blocking.v', BLOCKING), ('dev.v', set()))]
        jobs.append(pool.submit(from_file, work))
        # key32: a register behind a key of 32 bits is not found with random values, so the rule is needed
        jobs += [pool.submit(without, c, w, work) for c, w in (('rules/constants.v', {'sel'}), ('rules/key32.v', {'sel'}))]
        for j in jobs:
            ok, text = j.result()
            wrong += not ok
            print(('ok: ' if ok else 'WRONG: ') + text)
    print(f'{wrong} wrong')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
