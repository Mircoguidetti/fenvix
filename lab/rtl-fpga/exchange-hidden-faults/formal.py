"""The faults with a reason (refute.py), put inside the proofs for the modules of branch claude/extra-exchange-formal, checked for some tens of cycles from the reset. The files of that
branch are taken from git (commit below) and put in a folder outside the repository, next to the circuit of today: nothing is merged.

A proof that still passes is a strong argument, not enough alone. One that breaks does not say that the fault does harm: those properties are about every cycle of every signal of one module,
with neighbours that may do more than the real ones. The name of the broken property is written, to be read against the reason.

Needs OSS CAD Suite 2026-12-23 in PATH. Usage: formal.py [words of the fault] [--processes 3]"""
import argparse
import concurrent.futures
import io
import os
import subprocess
import sys
import tarfile

import board as B
import refute

COMMIT = '13ad25d66cb3bc432a981cda33a127a3261585d4'
LAB = os.path.dirname(B.HERE)
WORK = os.path.join(B.BUILD, 'formal')
# the job of that branch where each module is checked from the reset. Not fnxs_send.sv (one of the nine faults): its job, send-ind, is not over in 15 minutes on the right circuit, with 24 cycles
# nor with 16. With the fault it breaks a_quiet at cycle 5, a cycle that the right circuit passes: `quiet` with an address still up, the first cycle after off
JOBS = {'fnx4_consegna.sv': 'consegna-bmc', 'fnx4_raccolta.sv': 'raccolta-bmc', 'fnx4_passo.sv': 'passo-bmc', 'fnxs_exchange.sv': 'exchange-ind'}
DEPTH = {'exchange-ind': 22}


def prepare():
    repo = subprocess.run(['git', '-C', B.HERE, 'rev-parse', '--show-toplevel'], capture_output=True, text=True, check=True).stdout.strip()
    data = subprocess.run(['git', '-C', repo, 'archive', COMMIT, 'lab/rtl-fpga/extra-exchange-formal'], capture_output=True, check=True).stdout
    os.makedirs(WORK, exist_ok=True)
    with tarfile.open(fileobj=io.BytesIO(data)) as t:
        t.extractall(WORK, filter='data')
    lab = os.path.join(WORK, 'lab', 'rtl-fpga')
    for name in ('core-v4', 'scambio-pcim', 'exchange-shell'):
        if not os.path.islink(os.path.join(lab, name)):
            os.symlink(os.path.join(LAB, name), os.path.join(lab, name))
    return os.path.join(lab, 'extra-exchange-formal')


def one(job):
    fault, module, folder = job
    sys.path.insert(0, folder)
    os.environ['FV_BUILD'] = os.path.join(WORK, 'build')
    import jobs
    import run
    j = dict(next(x for x in jobs.JOBS if x['name'] == JOBS[module]))
    if j['name'] in DEPTH:
        j.update(mode='bmc', depth=DEPTH[j['name']], engine=jobs.BMC)
    j['timeout'] = 900
    what = None
    if fault:
        _, old, new = B.FAULTS[fault]
        what = dict(name=''.join(c if c.isalnum() else '-' for c in fault), file=module, old=old, new=new, expect=None)
    r = run.run(j, what)
    log = open(os.path.join(WORK, 'build', r['name'], 'log.txt'), encoding='utf-8').read()
    broken = sorted({x.split(' ')[0].split('.')[-1] for x in log.split('failed assertion ')[1:]})
    return fault, j['name'], r['status'], j['depth'], broken, r['seconds']


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('words', nargs='*')
    p.add_argument('--processes', type=int, default=3)
    a = p.parse_args()
    folder = prepare()
    faults = [(f, os.path.basename(B.FAULTS[f][0])) for f in refute.REASONS if f not in refute.TIMED and (not a.words or any(w in f for w in a.words))]
    faults = [(f, m) for f, m in faults if m in JOBS]
    todo = [(None, m, folder) for m in sorted({m for _, m in faults})] + [(f, m, folder) for f, m in faults]
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        for fault, job, status, depth, broken, seconds in e.map(one, todo):
            print(f'{status:8} {job}, {depth} cycles, {seconds} s:', fault or 'the right circuit', '| broken: ' + ', '.join(broken) if broken else '', flush=True)
            if not fault and status != 'PASS':
                sys.exit('the right circuit does not pass: the proof is of no use today')
