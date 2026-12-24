"""The 45 RISC-V test programs of the PicoRV32 repository (`tests/`, taken from riscv-tests) on the C++ model of the engine,
compared with Verilator (docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md).

Every program runs twice:
1. against Verilator, with `confronta` of phase 1: same outputs and state at every cycle on the strict bits (rule P1);
2. with the bench driven by the model alone, without Verilator: same text, final value, cycles and accesses.
Chip `base`: PicoRV32 already converted in phase 1, 37 programs. Chip `muldiv`: `chip_muldiv.v`, all 45.
In addition, counted apart, `ours/sltu.S`: in the 45 the sltu instruction is never there.

Usage:  source /home/claude/strumenti/ambiente.sh
        $FNX_STRUMENTI/venv/bin/python lab/rtl-fpga/fase5/riscv-tests-pico/run_tests.py [--work DIR] [--write FILE]
Exits with 1 if a program does not pass, is missing or is one too many, or if an undeclared name was never compared.
"""
import argparse
import concurrent.futures
import glob
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(HERE, '..', '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', 'modello')]
import confronto_verilator as CV  # noqa: E402  (adds fase1 and the compiler of phase 2 to the path)
import converti  # noqa: E402
import veloce  # noqa: E402
import verilator as V  # noqa: E402
from banco_pico import BancoPico  # noqa: E402
from confronto import Differenza  # noqa: E402

PICO_FOLDER = os.path.join(CV.STRUMENTI, 'src-picorv32')
PICO = os.path.join(PICO_FOLDER, 'picorv32.v')
TESTS = os.path.join(PICO_FOLDER, 'tests')
PICO_COMMIT = 'ef203c2b0a3fb793280f5114941416c425c5b461'
FNX_COMMIT = '83607f9c38114f8aecf9b9c60b22f30752bb213f'      # fase1/ and fase2/ are read at this commit
LINK = os.path.join(RTL, 'fase1', 'banco', 'firmware', 'link.ld')
END = 0x600D                                                    # start.S
LIMIT = 20000                                                   # cycles; the longest program uses fewer than 3,000
K = 4                                                           # like fase2/risultati/confronto-verilator-oggi.txt

WITHOUT_M = ('add addi and andi auipc beq bge bgeu blt bltu bne j jal jalr lb lbu lh lhu lui lw or ori sb sh simple '
             'sll slli slt slti sra srai srl srli sub sw xor xori').split()
WITH_M = 'div divu mul mulh mulhsu mulhu rem remu'.split()
OURS = ['sltu']                                                 # ours/<name>.S, not among the 45
OURS_FOLDER = os.path.join(HERE, 'ours')
# names that are always X in Verilator, with the reason. base: `pcpi_insn <= WITH_PCPI ? ... : 'bx` with WITH_PCPI = 0 and
# `trace_data <= 'bx` with ENABLE_TRACE = 0; muldiv: only the second (here PCPI is on). `uscita` (output): fase1 writes it
CHIPS = {'base': {'top': 'picorv32', 'files': [PICO], 'programs': WITHOUT_M + OURS,
                  'never_strict': {'uscita pcpi_insn', 'uscita trace_data'}},
         'muldiv': {'top': 'chip_muldiv', 'files': [PICO, os.path.join(HERE, 'chip_muldiv.v')],
                    'programs': sorted(WITHOUT_M + WITH_M) + OURS, 'never_strict': {'uscita trace_data'}}}


def mark_unfinished(path):
    """the results file of before does not stay there if this run stops halfway."""
    if path:
        with open(path, 'w') as f:
            f.write('RUN NOT FINISHED\n')


def check_sources():
    """fase1/, fase2/ and contratti/isa.csv equal to the fixed commit; PicoRV32 at its commit, unmodified."""
    r = subprocess.run(['git', '-C', RTL, 'status', '--porcelain', '--', 'fase1', 'fase2',
                        '../../docs/rtl-fpga/contratti/isa.csv'], capture_output=True, text=True, check=True)
    d = subprocess.run(['git', '-C', RTL, 'diff', '--name-only', FNX_COMMIT, '--', 'fase1', 'fase2',
                        '../../docs/rtl-fpga/contratti/isa.csv'], capture_output=True, text=True, check=True)
    if r.stdout or d.stdout:
        raise SystemExit(f'fase1/, fase2/ or isa.csv differ from commit {FNX_COMMIT[:8]}:\n{r.stdout}{d.stdout}')
    h = subprocess.run(['git', '-C', PICO_FOLDER, 'rev-parse', 'HEAD'], capture_output=True, text=True, check=True)
    s = subprocess.run(['git', '-C', PICO_FOLDER, 'status', '--porcelain'], capture_output=True, text=True, check=True)
    if h.stdout.strip() != PICO_COMMIT or s.stdout:
        raise SystemExit(f'PicoRV32 is not at commit {PICO_COMMIT[:7]} unmodified: {h.stdout}{s.stdout}')


def check_list(folder):
    """the programs in the folder are exactly the 45 expected ones: a lost one does not go unnoticed."""
    found = {os.path.basename(x)[:-2] for x in glob.glob(os.path.join(folder, '*.S'))}
    expected = set(WITHOUT_M + WITH_M)
    if len(WITHOUT_M) != 37 or len(expected) != 45 or found != expected:
        raise SystemExit(f'programs other than the 45 expected: missing {sorted(expected - found)}, extra '
                         f'{sorted(found - expected)}')


def compile_program(name, out, folder=TESTS):
    """<folder>/<name>.S (or ours/) with start.S, like the Makefile of PicoRV32 (same definitions): the bytes to put
    at 0."""
    source = os.path.join(OURS_FOLDER if name in OURS else folder, name + '.S')
    os.makedirs(out, exist_ok=True)
    base = os.path.join(out, name)
    cc = ['clang', '--target=riscv32', '-march=rv32im', '-mabi=ilp32', '-c']
    for cmd in ([*cc, f'-DPROGRAM={name}', f'-DPROGRAM_RET={name}_ret', os.path.join(HERE, 'start.S'), '-o', base + '.start.o'],
                [*cc, f'-I{folder}', f'-DTEST_FUNC_NAME={name}', f'-DTEST_FUNC_TXT="{name}"',
                 f'-DTEST_FUNC_RET={name}_ret', source, '-o', base + '.o'],
                ['ld.lld', '-m', 'elf32lriscv', '-T', LINK, base + '.start.o', base + '.o', '-o', base + '.elf'],
                ['llvm-objcopy', '-O', 'binary', base + '.elf', base + '.bin']):
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f'{name}: {" ".join(cmd)}\n{r.stderr}')
    with open(base + '.bin', 'rb') as f:
        return f.read()


def prepare_chip(chip, work):
    """converts the chip, compiles it for the engine and builds the two Verilators."""
    c = CHIPS[chip]
    dest = os.path.join(work, chip)
    os.makedirs(dest, exist_ok=True)
    text, _info = converti.mlir_da_verilog(c['files'], c['top'])
    f, _r = converti.converti_testo(text, 'verilog')
    with open(os.path.join(dest, 'chip.fnx'), 'w') as g:
        g.write(f.testo())
    ins = [(n, w) for _i, n, w in f.ingressi]
    outs = [(n, f.larghezza(v)) for n, v in f.uscite]
    with concurrent.futures.ThreadPoolExecutor(2) as pool:       # two builds in different folders
        so = list(pool.map(lambda xi: V.compila(c['files'], c['top'], os.path.join(dest, f'vl{xi[0]}'), ins, outs, f.clock,
                                                x_assign=xi[0], x_initial=xi[1]), (('0', '0'), ('1', 'unique'))))
    program, info = CV.compila_programma(f, 1, K)
    return {'chip': chip, 'fnx': f, 'so': so, 'ins': ins, 'outs': outs, 'program': program, 'info': info}


def ready_for(pr, firmware):
    """the dictionary that `confronto_verilator.corri` wants, with our firmware in the bench."""
    top, f = CHIPS[pr['chip']]['top'], pr['fnx']

    def vl():
        return tuple(V.ModelloVerilator(so, top, pr['ins'], pr['outs'], f.clock, rand_reset=k)
                     for k, so in enumerate(pr['so']))
    return {'fnx': f, 'vl': vl, 'banco': lambda: BancoPico(firmware), 'top': top, 'strada': 'verilog', 'nomi': None}


def run_model_alone(program, firmware, limit=LIMIT):
    """run 2: the bench sees only the outputs of the model, as in the product."""
    m, bench = veloce.Macchina(program), BancoPico(firmware)
    k = 0
    while k < limit and not bench.finito:
        m.scrivi_ingressi(bench.ingressi(k))
        bench.osserva(k, m.vcycle()['uscite'])
        k += 1
    return bench, k


def judge(name, bench):
    """the reasons why a program did not pass (empty list: passed)."""
    e = []
    if not bench.finito:
        e.append('the chip did not stop within the cycle limit')
    if bench.testo != f'{name}..OK\n':
        e.append(f'text {bench.testo!r}')
    if bench.fine != END:
        e.append(f'final value {bench.fine}')
    return e


def test_one(pr, name, firmware, program=None, limit=LIMIT):
    """the two runs of a program. Gives a dictionary: errors (list), cycles, accesses, hash, never_strict."""
    program = program or pr['program']
    r = {'name': name, 'errors': [], 'kind': None, 'never_strict': None, 'text': None}
    try:
        c, bench, _mod = CV.corri(ready_for(pr, firmware), program, limit)
    except Differenza as x:
        # a name that the bench cannot read is a limit of the bench, not a wrong result of the model
        r['kind'] = 'coverage' if '(H5)' in str(x) else 'difference'
        r['errors'].append(f'{"COVERAGE OF THE NAMES" if r["kind"] == "coverage" else "DIFFERENCE FROM VERILATOR"}: {x}')
        return r
    except veloce.ErroreModello as x:        # the model stops by itself (strict rules of the ISA)
        r['kind'] = 'model error'
        r['errors'].append(f'MODEL ERROR: {x}')
        return r
    r.update(cycles=c['cicli'], accesses=bench.accessi, hash=c['hash_finale'], never_strict=set(c['mai_stretti']),
             strict_bits=c['bit_ciclo_stretti'], x_bits=c['bit_ciclo_x'], text=bench.testo)
    r['errors'] += judge(name, bench)
    alone, cycles = run_model_alone(program, firmware, limit)
    a = (alone.testo, alone.fine, cycles, alone.accessi, bytes(alone.mem))
    b = (bench.testo, bench.fine, c['cicli'], bench.accessi, bytes(bench.mem))
    if a != b:
        r['errors'].append(f'the run with the model alone is different: {a[:4]} against {b[:4]}')
    return r


def verdict(chip, rr):
    """(names never compared strictly in any run, errors of the whole chip)."""
    c, e = CHIPS[chip], []
    if sorted(r['name'] for r in rr) != sorted(c['programs']):
        e.append('the programs run are not the expected ones')
    if any(r['errors'] for r in rr):
        e.append('programs not passed')
    # a name that is strict in at least one run was compared: what counts is the ones never strict in any
    finished = [r['never_strict'] for r in rr if r['never_strict'] is not None]
    never = set.intersection(*finished) if finished else set()
    if never != c['never_strict']:
        e.append(f'never-strict names other than the declared ones {sorted(c["never_strict"])}')
    return never, e


READY = {}                                   # filled before the processes are created (fork): the models are not copied


def _job(x):
    chip, name, firmware = x
    return chip, test_one(READY[chip], name, firmware)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--work', default='/tmp/riscv-tests-pico')
    p.add_argument('--write')
    a = p.parse_args()
    mark_unfinished(a.write)
    check_sources()
    check_list(TESTS)
    lines = []

    def say(s):
        print(s, flush=True)
        lines.append(s)
    say(f'# RISC-V tests of PicoRV32 on the C++ model against Verilator (run_tests.py; fase1 and fase2 at commit '
        f'{FNX_COMMIT[:8]}, PicoRV32 {PICO_COMMIT[:7]}); everything MEASURED')
    firmware = {n: compile_program(n, os.path.join(a.work, 'programs')) for n in WITHOUT_M + WITH_M + OURS}
    veloce.libreria()                        # builds it once only, before the processes
    t0 = time.time()
    for chip in CHIPS:
        READY[chip] = prepare_chip(chip, a.work)
    t_prep = time.time() - t0
    jobs = [(chip, n, firmware[n]) for chip in CHIPS for n in CHIPS[chip]['programs']]
    t0 = time.time()
    results = {chip: [] for chip in CHIPS}
    with concurrent.futures.ProcessPoolExecutor(os.cpu_count()) as pool:
        for chip, r in pool.map(_job, jobs):
            results[chip].append(r)
    t_runs = time.time() - t0
    wrong = False
    for chip, rr in results.items():
        pr = READY[chip]
        say(f'## {chip}: module {CHIPS[chip]["top"]}, FNX-IR {len(pr["fnx"].nodi)} operations, {len(pr["fnx"].regs)} '
            f'registers; k = {pr["info"]["k"]}, VCPL {pr["info"]["vcpl"]}')
        say('program cycles accesses final_hash strict_bits X_bits outcome')
        for r in rr:
            if r['errors']:
                say(f'{r["name"]} NOT PASSED: {"; ".join(r["errors"])}')
            else:
                say(f'{r["name"]} {r["cycles"]} {r["accesses"]} {r["hash"]} {r["strict_bits"]} {r["x_bits"]} passed')
        good = [r for r in rr if not r['errors']]
        never, errors = verdict(chip, rr)
        n = [sum(x in OURS for x in xs) for xs in ([r['name'] for r in good], CHIPS[chip]['programs'])]
        say(f'{chip}: passed {len(good) - n[0]} of {len(CHIPS[chip]["programs"]) - n[1]} of the collection and {n[0]} of {n[1]} '
            f'ours {OURS}; cycles compared '
            f'{sum(r["cycles"] for r in good)}; names never compared strictly in any run: {sorted(never)}')
        if errors:
            wrong = True
            say(f'ERROR: {"; ".join(errors)}')
    say(f'outcome: {"NOT PASSED" if wrong else "ALL PASSED"} (preparation {t_prep:.0f} s, runs {t_runs:.0f} s)')
    if a.write:
        with open(a.write, 'w') as g:
            g.write('\n'.join(lines) + '\n')
    return 1 if wrong else 0


if __name__ == '__main__':
    sys.exit(main())
