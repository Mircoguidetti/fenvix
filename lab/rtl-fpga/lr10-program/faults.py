"""Faults put in on purpose (R6): does the comparison with Verilator stop?

Usage: python3 -I faults.py RUN_MODEL PROGRAM.fnxm WORDS.hex REFERENCE.txt BUS.txt OUT [--instructions N] [--seed S] [--jobs J] [--cycles C]
  REFERENCE.txt: the run without faults in Verilator (run_verilator). BUS.txt: the published chip (count_cycles.sh), to know
  which words core 0 reads.
Three kinds, each run from reset and compared with compare.py; the final state is compared with that of the run without faults:
  instructions  N compiled instructions picked at random among those that compute (AND<->OR, XOR->OR, ADD<->SUB, SEQ->SLTU, the two
                sides of MUX swapped, one bit of the table number of LUT)
  word          one bit of the first word of the program read over the bus, and one bit of a word never read
  register      one bit of one register of one engine core, once, half way
A fault that nobody sees is printed as such: it is not an error of this script. Exit 1 if the run without faults differs, if the
fault in the word that is read goes unseen, or if a run or a comparison was not made (RUN FAILED: never counted as seen).
"""
import argparse
import os
import random
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from prepare_original import BUS  # noqa: E402

SWAP = {'AND': 'OR', 'OR': 'AND', 'XOR': 'OR', 'ADD': 'SUB', 'SUB': 'ADD', 'SEQ': 'SLTU'}


def words_read(bus):
    """indexes of the 64-bit words read over the memory bus, in order"""
    col = {n: i + 1 for i, (n, _w, _s) in enumerate(BUS)}
    found = []
    with open(bus, encoding='ascii') as h:
        for line in h:
            x = line.split()
            if x[0] == '0' and x[col['mem_a_valid']] == '1' and x[col['mem_a_ready']] == '1' and int(x[col['mem_a_bits_opcode']], 16) == 4:
                i = int(x[col['mem_a_bits_address']], 16) % 65536 // 8
                found += range(i, i + max(1, 2 ** int(x[col['mem_a_bits_size']], 16) // 8))
    return list(dict.fromkeys(found))


def main():
    p = argparse.ArgumentParser()
    for n in ('run_model', 'program', 'words', 'reference', 'bus', 'out'):
        p.add_argument(n)
    p.add_argument('--instructions', type=int, default=12)
    p.add_argument('--seed', type=int, default=1)
    p.add_argument('--jobs', type=int, default=4)
    p.add_argument('--cycles', type=int, default=20000)
    a = p.parse_args()
    os.makedirs(a.out, exist_ok=True)
    rows = open(a.program, encoding='ascii').read().split('\n')
    names = next(r for r in rows if r.startswith('OPS ')).split()[2:]
    code = {n: str(i) for i, n in enumerate(names)}
    first = next(i for i, r in enumerate(rows) if r.startswith('E ')) + 1
    count = int(rows[first - 1].split()[1])
    rnd = random.Random(a.seed)
    jobs = [('no fault', a.program, a.words, [])]

    pickable = [i for i in range(first, first + count) if names[int(rows[i].split()[2])] in (*SWAP, 'MUX', 'LUT')]
    for n, i in enumerate(sorted(rnd.sample(pickable, a.instructions))):
        x = rows[i].split()                                # cycle core op rd a b c d k lo w v f base core slot text
        op, what = names[int(x[2])], ''
        if op == 'MUX':
            x[4], x[5] = x[5], x[4]
            what = 'sides swapped'
        elif op == 'LUT':
            x[12] = str(int(x[12]) ^ 1)
            what = 'another table'
        else:
            x[2] = code[SWAP[op]]
            what = f'becomes {SWAP[op]}'
        assert ' '.join(x) != rows[i]
        name = f'{a.out}/instruction-{n}.fnxm'
        with open(name, 'w', encoding='ascii') as h:
            h.write('\n'.join(rows[:i] + [' '.join(x)] + rows[i + 1:]))
        jobs.append((f'instruction: slot {x[0]}, engine core {x[1]}, {op} {what}', name, a.words, []))

    hexes = open(a.words, encoding='ascii').read().split()
    read = words_read(a.bus)
    unread = max(i for i, v in enumerate(hexes) if int(v, 16) and i not in set(read))
    for kind, i in (('read', read[0]), ('never read', unread)):
        changed = list(hexes)
        changed[i] = f'{int(changed[i], 16) ^ 1 << 9:016x}'
        name = f'{a.out}/words-{i}.hex'
        with open(name, 'w', encoding='ascii') as h:
            h.write('\n'.join(changed) + '\n')
        jobs.append((f'word {i} of the program ({kind}), bit 9', a.program, name, []))
    k = next(i for i, r in enumerate(rows) if r.startswith('REG ')) + 1
    hit = [r.split() for r in rows[k:k + int(rows[k - 1].split()[1])]]
    pc = next(r for r in hit if bytes.fromhex(r[0]).decode().endswith('tile_prci_domain/tile_reset_domain_tile/core/ex_reg_pc'))
    middle = sum(1 for _ in open(a.reference, encoding='ascii')) // 2
    jobs.append((f'register: ex_reg_pc of core 0, bit 3, cycle {middle}', a.program, a.words, ['--fault', f'{middle}:{pc[4]}:{pc[5]}:3']))

    def run(job):
        n, (what, program, words, more) = job
        trace, state = f'{a.out}/{n}.txt', f'{a.out}/{n}.state'
        for old in (trace, state):
            if os.path.exists(old):
                os.remove(old)
        r = subprocess.run([a.run_model, program, words, '--cycles', str(a.cycles), '--threads', '1', '--trace', trace, '--state', state, *more],
                           capture_output=True, text=True)
        c = subprocess.run([sys.executable, '-I', os.path.join(HERE, 'compare.py'), trace, a.reference], capture_output=True, text=True)
        return r.returncode, (r.stdout + r.stderr).strip().split('\n')[-1], c.returncode, (c.stdout + c.stderr).strip(), state

    with ThreadPoolExecutor(a.jobs) as pool:
        results = list(pool.map(run, enumerate(jobs)))
    bad, random_seen = False, 0
    for (what, *_), (code_, said, different, message, state) in zip(jobs, results):
        if code_ == 1 and said.startswith('STOPPED at cycle') and 'written' not in said and 'saved' not in said:
            verdict = f'SEEN, the model refuses: {said[:160]}'
        elif code_ not in (0, 3) or different not in (0, 1) or not message.startswith(('EQUAL', 'DIFFERENT')):
            verdict = f'RUN FAILED: exit {code_}, {said[:160]}; {message[-160:]}'
        elif different:
            verdict = f'SEEN in the outputs: {message[:160]}'
        else:
            s, clean = open(state, 'rb').read(), open(results[0][4], 'rb').read()
            n = sum(s[i:i + 2] != clean[i:i + 2] for i in range(0, len(clean), 2))
            verdict = f'outputs equal, {n} words of the final state differ' if n else 'NOT SEEN: outputs and final state equal'
        print(f'{what}: {verdict}', flush=True)
        hit_ = verdict.startswith(('SEEN', 'outputs equal'))
        random_seen += hit_ and what.startswith('instruction')
        bad |= verdict.startswith('RUN FAILED') or what == 'no fault' and hit_ or '(read)' in what and 'in the outputs' not in verdict
    print(f'{random_seen} of {a.instructions} changed instructions seen; {len(read)} words of the program read over the bus')
    sys.exit(bad)


if __name__ == '__main__':
    main()
