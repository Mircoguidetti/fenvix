"""U3: the rules that say which registers cannot be written (deposit_check.py), on the chips that the reviewers of the plan found
and on some more. For each one the list written here must come out; then, with the rule of the `full_case` taken away, the check
with random values must find the registers that random values can find (the second net), and the engine must stop the others.
Usage: venv/bin/python -I prova_rules.py WORK [picorv32.v]"""
import os
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'g1-g2'))
import deposit_check as DC  # noqa: E402
import genera as G  # noqa: E402
import programma as PR  # noqa: E402

CASES = {'rules/key32.v': {'pre', 'sel'}, 'rules/below.v': None, 'rules/condition.v': {'good', 'm1', 'mode', 'sel'},
         'rules/labels.v': {'ka', 'kb', 'sel'}, 'rules/arm.v': {'err', 'ph', 'sel'}, 'rules/constants.v': {'sel', 'st'},
         'rules/first_value.v': {'sel', 'st'}, 'c1.v': {'mode', 'sel'}, 'dev.v': set()}
EARLY = {('early.v', 1): set(), ('early.v', 2): {'ptr'}, ('dev.v', 2): {'p'}}


def cannot(c, want):
    """the rule of the full_case"""
    chip, top = os.path.join(HERE, 'chips', c), os.path.basename(c)[:-2]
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


def without(c, found, work):
    """without the rule: what the check with random values finds alone"""
    chip, top = os.path.join(HERE, 'chips', c), os.path.basename(c)[:-2]
    f, _r, _p = PR.fewest_kept(chip, top)
    p, fnxm, _i = PR.prepara(f, os.path.join(work, top), top)
    rows, _report = DC.table(chip, top, f, p, fnxm, G._path, True, ())
    got = {x[0] for x in rows if x[-1] and 'then give different values' in x[-1]}
    return got == found, f'{top}, without the rule: the random check finds {", ".join(sorted(got)) or "none"}'


def main():
    work, wrong = os.path.abspath(sys.argv[1]), 0
    os.makedirs(work, exist_ok=True)
    pico = {} if len(sys.argv) < 3 else {os.path.abspath(sys.argv[2]): {'mem_wordsize'}}
    with ProcessPoolExecutor(4) as pool:
        jobs = [pool.submit(cannot, c, w) for c, w in {**pico, **CASES}.items()]
        jobs += [pool.submit(early, c, n, w, work) for (c, n), w in EARLY.items()]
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
