#!/usr/bin/env python3
"""Proof 3 of the assignment: the loader and the program of the hours on the whole CL, as it is built, with two clocks, reached only from the ports of AWS.
Usage: on_the_circuit.py good FOLDER [--processes 4] [--only TEXT]        every recording with every FPGA that can be the real one, 24 rounds, each in its own machine
       on_the_circuit.py stop FOLDER                                      `long` stopped by a signal, 2 minutes
       on_the_circuit.py faults FOLDER [--processes 4] [--only REGEX]     one thing wrong for each run (bench/cl_bench.cpp): the program must see it, and say it
FOLDER: written by record.py. `good`: about 6 minutes with 4 processes; `faults`: about 5."""
import argparse
import concurrent.futures
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cl_build  # noqa: E402
import words as W  # noqa: E402

QUICK = ['--stall-us', '20000', '--progress-s', '0.01']                      # simulated time: 1 s is 4,000,000 cycles, half a minute
CLOCK_IS_THERE = ('    TRY(clock_is_there(s));\n    const uint64_t since = aws_now();', '    const uint64_t since = aws_now();')
# the computer stands still once, while a message that is not right waits to be put right: 960,000 cycles, more than the 2-3 times 2^18 of error 6
STILL = ("  aws_relax();\n  const uint64_t now = aws_now();\n  if (s->loop_ns", """  aws_relax();
  static int once;
  int waits = 0;
  for (int i = 0; i < 8; i++) waits |= s->m.peers.fpga[i].repair.wait != 0;
  if (waits && !once) { once = 1; const uint64_t t = aws_now(); while (aws_now() - t < 240000000) aws_relax(); }
  const uint64_t now = aws_now();
  if (s->loop_ns""")
NOT_OFF = ('  if (mx_close(&s->m)) bad', '  static int times;\n  if (mx_close(&s->m) || !times++) bad')
CLOCK_AFTER_READ = ('from %#x has failed", n, address);\n  TRY(clock_is_there(s));', 'from %#x has failed", n, address);')


def run(program, recordings, what, options, fault='', seed=1, reload=False, out=None):
    """(exit code, output) of `program` (cl_build.board) on a machine of its own"""
    root = tempfile.mkdtemp(prefix='small-cl-')
    try:
        env = dict(os.environ, SMALL_BENCH_ROOT=root, SMALL_BENCH=fault, SMALL_BENCH_SEED=str(seed))
        more = ['--reload', f'touch {root}/reload'] if reload else []
        r = subprocess.run([program, what, recordings, '--root', root, *QUICK, *options, *more, *(['--out', out] if out else [])], capture_output=True, text=True, env=env, timeout=900)
        return r.returncode, r.stdout + r.stderr
    finally:
        shutil.rmtree(root)


def stopped(text):
    """the circuit, asked after the program has ended, is off and does not write"""
    return re.search(r'^BENCH\|end\|exchange stopped\|0 writes after it\|', text, re.M) is not None


def a_table(recordings, name):
    """an address of the tables of the machine (zones 1 to 5, that the host cannot read) with a word that is not 0 and is not the last of its piece"""
    data = open(os.path.join(recordings, name + '.fnxw'), 'rb').read()
    h, at = W.header(data), W.HEADER.size
    found = {}
    for _ in range(h['loads']):
        a, n = W.struct.unpack_from('<2I', data, at)
        count, at = n & 0x3FFFFFFF, at + 8
        if not n & W.ZEROS:
            values = W.struct.unpack_from(f'<{count}Q', data, at)
            at += 8 * count
            for i, v in enumerate(values[:-1]):
                if a >= W.MACHINE and a >> 28 & 7 and v and values[i + 1] != v:
                    found.setdefault(a >> 28 & 7, a + i)
    return found


def bad_files(rec, to):
    """copies of a recording with one thing wrong each; `sealed`: with a digest that is right all the same"""
    real = os.path.join(rec, 'early-0-2')
    data = open(real + '.0.fnxw', 'rb').read()
    size = lambda name, v: W.sealed(data[:8 + 4 * W.SHAPE_ORDER.index(name)] + W.struct.pack('<I', v) + data[12 + 4 * W.SHAPE_ORDER.index(name):])         # noqa: E731
    # a word of the program that core 0 loads (the first piece that is not zeros in its space 2), and one of the state that must be there at the end
    at, h, found = W.HEADER.size, W.header(data), []
    for i in range(h['loads'] + h['states']):
        a, n = W.struct.unpack_from('<2I', data, at)
        if not n & W.ZEROS:
            if len(found) == 0 and a >> 18 == 2 or len(found) == 1 and i >= h['loads']:
                found.append(at + 8)
            at += 8 * (n & 0x3FFFFFFF)
        at += 8
    changed, other_end = (data[:k] + bytes([data[k] ^ 1]) + data[k + 1:] for k in found)
    for name, d, r in (('changed-word', changed, real), ('sealed-end', W.sealed(other_end), real), ('other-recording', data, os.path.join(rec, 'pauses-0-2')), ('cut', data[:-40], real),
                       ('other-cores', size('nx', 5), real), ('other-latency', size('l', 13), real), ('more-memory', size('w', 65536), real)):
        shutil.copy(r + '.fnxr', os.path.join(to, name + '.fnxr'))
        with open(os.path.join(to, name + '.0.fnxw'), 'wb') as f:
            f.write(d)
    shutil.copy(real + '.fnxr', os.path.join(to, 'other-real.fnxr'))
    shutil.copy(real + '.0.fnxw', os.path.join(to, 'other-real.1.fnxw'))


def faults(rec):
    """[(name, what the program does, options, fault of the bench, changes in our C, what it must say, exit code)]"""
    early, stop = 'early-0-2.0', 'stop-0-2.0'
    of = lambda x, *more: ['--only', x, *more]                               # noqa: E731
    reg = lambda n: hex(0x200 + 4 * n)                                       # noqa: E731
    wrong = a_table(rec, early)[3]                                            # the tables are read only by the run: the state at the end shows it
    out = [
        ('a register write is lost: the length of the run', 'short', of(early), 'lose_poke=0x5C:1', None, 'register 0x5c is', 1),
        ('a register write is lost: the reset of the cores', 'short', of(early), 'lose_poke=0x30:1', None, 'register 0x30 is', 1),
        ('a register write is lost: the start', 'short', of(early), 'lose_poke=0x44:5', None, 'nothing moves|does not stop|stopped at Vcycle', 1),
        ('the address of a ring is lost', 'short', of(early), f'lose_poke={reg(40)}:-1', None, 'registers of the exchange do not keep', 1),
        ('the address of the bells is lost', 'short', of(early), f'lose_poke={reg(8)}:-1', None, 'registers of the exchange do not keep', 1),
        ('nothing arrives of a DMA', 'short', of(early), 'lose_dma=7', None, 'have arrived', 1),
        ('half a DMA arrives', 'short', of(early), 'half_dma=1', None, 'have arrived', 1),
        ('a wire of the address of the memories', 'memory', [], 'mem_wire=14', None, 'memory at', 1),
        ('a read of all ones, once: it goes on', 'short', of(early), 'ones_peek=50', None, r'SMALL\|short\|OK', 0),
        ('the FPGA is not there any more', 'short', of(early), 'dead=3', None, 'the FPGA does not answer', 1),
        ('an error bit in 0x08', 'short', of(early), 'error=3', None, 'errors 0x1 of the CL', 1),
        ('the clock of the cores is lost in a run', 'short', of(early), 'clock=3', None, 'the clock of the cores has been lost', 1),
        ('the clock of the cores is lost in a DMA', 'short', of(early), 'clock_dma=5', None, 'the clock of the cores has been lost', 1),
        ('the same, and 0x34 is not read after a DMA to the card', 'short', of(early), '', {'board.c': [CLOCK_IS_THERE]}, 'after a DMA the first thing looked at is not 0x34', 1),
        ('the same, and 0x34 is not read after a DMA from the card', 'short', of(early), '', {'board.c': [CLOCK_AFTER_READ]}, 'after a DMA the first thing looked at is not 0x34', 1),
        ('another AFI: the identity', 'short', of(early), 'identity=0x464E5832', None, 'it is not our AFI', 1),
        ('another AFI: the version', 'short', of(early), 'version=2', None, 'it is not our AFI', 1),
        ('another AFI: the frequency', 'short', of(early), '', {'board.c': [('  s->mhz10 = mhz10;\n', '  s->mhz10 = mhz10 + 40;\n')]}, 'the cores should be on, at 214.0 MHz', 1),
        ('another AFI: more queues', 'short', of(early), '', {'run.c': [('struct shape shape = THE_SHAPE;', 'struct shape shape = THE_SHAPE; shape.xf = 256;')]}, 'the circuit has XF = 512, it should be 256', 1),
        ('another AFI: DP', 'short', of(early), '', {'board.c': [('!= THE_DP)', '!= THE_DP + 1)')]}, 'the circuit has DP = 3', 1),
        ('the computer stands still for 4 ms: written, and done again', 'short', of(early), '', {'board.c': [STILL]}, r'disturbed: (.|\n)*SMALL\|short\|OK(.|\n)*by the computer\|1\|longest pause in a round 240', 0),
        ('the same, and in that round the state is wrong', 'short', of(early), f'shift_dma={wrong:x}', {'board.c': [STILL]}, r'FAILURE: (.|\n)*state at the end', 1),
        ('the same, and after that round the exchange does not stop: a failure, and it goes on with the AFI loaded again', 'short', of(early), '', {'board.c': [STILL, NOT_OFF]}, r'disturbed: (.|\n)*FAILURE: the exchange does not stop(.|\n)*rounds right 2[4-9]', 1),
        ('there is no driver for the DMA', 'short', of(early), 'no_driver=1', None, 'is the xdma driver loaded', 1),
        ('the shell takes no more writes', 'short', of(early), 'stuck=3', None, 'nothing moves(.|\n)*do not stop, load their AFI again', 1),
        ('the shell takes no more writes, the AFI is loaded again: the next recordings are right', 'short', of('early-0-2'), 'stuck=3', None, r'calls 2\|rounds right 2[4-9]', 1),
        ('the FPGA is lost, the AFI is loaded again: the next recordings are right', 'short', of('early-0-2'), 'dead=3', None, r'calls 2\|rounds right 2[4-9]', 1),
    ]
    bad = lambda name: ['--only', name]                                     # noqa: E731    the files of bad_files()
    out += [(f'files: {name}', 'short', bad(name), '', None, says, rc) for name, says, rc in (
        ('changed-word', 'has been changed: its digest is wrong', 3), ('other-recording', 'goes with another recording', 3), ('cut', 'has been changed|is not a whole file', 3),
        ('other-cores', 'for a circuit with NX = 5, ours has 4: another shape', 3), ('other-latency', 'for a circuit with L = 13, ours has 14: another shape', 3),
        ('more-memory', 'for a circuit with W = 65536, ours has 32768: another shape', 3), ('other-real', 'another real one, than its recording', 3),
        ('sealed-end', 'state at the end', 1))]
    core = W.struct.unpack_from('<2I', open(os.path.join(rec, stop + '.fnxw'), 'rb').read(), W.HEADER.size)[0]
    for name, address, says in [('a register of a core', core, 'the word read back'), *((f'zone {z} of the machine, that cannot be read back', a, '') for z, a in sorted(a_table(rec, stop).items()))]:
        out.append((f'a word of {name} goes to the place after', 'short', of(stop), f'shift_dma={address:x}', None, says or 'FAILURE', 1))
        out.append((f'a word of {name} is not written', 'short', of(stop), f'lose_word={address:x}', None, 'have arrived', 1))
        if says:                                                             # in the others a changed bit can go by unseen: the DMA carries the CRC of PCIe, and a program may not feel it
            out.append((f'a word of {name} arrives with a bit changed', 'short', of(stop), f'flip_word={address:x}', None, says, 1))
    return out


def stop_halfway(rec):
    """`long`, after the sweep and with the rings gone round (here after 100 lines), is told to stop in the middle of a call: exit code 2, never "OK", and the circuit is off"""
    root = tempfile.mkdtemp(prefix='small-cl-')
    p = subprocess.Popen([cl_build.board(), 'long', rec, '--only', 'early-0-2.0', '--root', root, *QUICK, '--positions', '100', '--minutes', '600', '--out', root],
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=dict(os.environ, SMALL_BENCH_ROOT=root, SMALL_BENCH='', SMALL_BENCH_SEED='1'))
    try:
        calls = os.path.join(root, 'results.jsonl')
        while p.poll() is None and (not os.path.exists(calls) or open(calls).read().count('\n') < 2):
            time.sleep(0.5)
        time.sleep(3)
        p.terminate()
        text = p.communicate(timeout=120)[0]
        good = p.returncode == 2 and 'SMALL|long|OK' not in text and stopped(text) and 'BENCH|WRONG' not in text and open(calls).read().count('\n') == 3
        print(('ok' if good else f'NO exit code {p.returncode}'), 'long, told to stop halfway:', next((x for x in text.splitlines() if x.startswith('SMALL|long')), ''), '' if good else text[-1500:])
        return not good
    finally:
        p.kill()
        shutil.rmtree(root)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('what', choices=('good', 'faults', 'stop'))
    p.add_argument('folder')
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('--only', default='')
    a = p.parse_args()
    if a.what == 'stop':
        return stop_halfway(a.folder)
    if a.what == 'good':
        names = sorted(os.path.basename(x)[:-5] for x in glob.glob(os.path.join(a.folder, '*.fnxw')))
        jobs = [(n, 'short', ['--only', n], '', None, r'SMALL\|short\|OK', 0) for n in names if a.only in n]
    else:
        jobs = [j for j in faults(a.folder) if re.search(a.only, j[0])]
    files = tempfile.mkdtemp(prefix='small-cl-files-')
    bad_files(a.folder, files)
    programs = [cl_build.board(j[4]) for j in jobs]

    def one(i_job):
        i, (name, what, options, fault, _changes, _says, _rc) = i_job
        t = time.time()
        return (*run(programs[i], files if name.startswith('files: ') else a.folder, what, options, fault, seed=i + 1, reload='again' in name), time.time() - t)
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for (name, *_x, says, rc), (code, text, t) in zip(jobs, pool.map(one, enumerate(jobs))):
            why = f'exit code {code}, not {rc}' if code != rc else f'it does not say "{says}"' if not re.search(says, text) else ''
            # refused (3): the FPGA has not been touched. An FPGA that is lost cannot be asked; and what the bench itself has refused ends there
            if not why and code != 3 and 'BENCH|WRONG' not in text and 'not to be asked' not in text and 'cannot be loaded again' not in text and not stopped(text):
                why = 'the exchange is still on at the end'
            if a.what == 'good' and 'BENCH|WRONG' in text:
                why = 'the referee has something to say'
            bad += bool(why)
            said = next((x for x in text.splitlines() if x.startswith(('FAILURE', 'BENCH|WRONG'))), next((x for x in text.splitlines() if 'compared' in x), ''))
            asked = [re.search(p, text) for p in (r'rounds right (\d+)', r'positions\|(\d+) lines', r'BENCH\|asked\|(.*)')]
            if a.what == 'good' and all(asked):                                # for cost.py --counted
                said += '|asked: rounds {}, lines {}, {}'.format(*(x[1] for x in asked))
            print(f'{"NO" if why else "ok"} {name} ({t:.0f} s): {why or said[:260]}', flush=True)
            if why:
                print(text[-1800:], flush=True)
    shutil.rmtree(files)
    print(f'{len(jobs) - bad} of {len(jobs)} as they should be')
    return bool(bad) or not jobs


if __name__ == '__main__':
    raise SystemExit(main())
