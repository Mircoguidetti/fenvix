#!/usr/bin/env python3
"""Proof 4 of the assignment: aws/small_payload.sh inside on_machine.sh and the user data of f2-exchange-prep as they are, with their fake AWS. The card is the simulated one of
cl_build.py: the whole circuit, so "the exchange is off" is what the circuit says. A minute of on_machine.sh lasts one second.
Usage: test_payload.py [case ...]     environment: AWS_FPGA, FNX_AWSCLI, SMALL_BUILD. JOBS=4; about 5 minutes
What is fake: huge pages, the tools of AWS that load an image, the XDMA driver, the card. What is real: the download, the SDK from the real repository (from a local copy) and its
build, the build of small_run with the archive of the sources (case `whole`, from an empty folder), and everything that small_run does."""
import concurrent.futures
import json
import os
import re
import subprocess
import sys
import tarfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cl_build  # noqa: E402
sys.path.insert(0, cl_build.lab('f2-exchange-prep', 'aws', 'tests'))
import test_aws  # noqa: E402
_run = subprocess.run
test_aws.subprocess = type(sys)('subprocess')                                  # their machine has 250 s: the simulated card wants more
test_aws.subprocess.__dict__.update({**subprocess.__dict__, 'run': lambda *a, **k: _run(*a, **{**k, **({'timeout': 900} if k.get('timeout') == 250 else {})})})

AWS = os.path.join('lab', 'rtl-fpga', 'small-cl', 'aws')
PAYLOAD, MORE = f'{AWS}/small_payload.sh', f'{AWS}/small-sources.tar.xz {AWS}/small-recordings.tar.xz'
LIMITS = 'CAP_MIN=1200\nPREP_MAX_MIN=230\nRUN_MAX_MIN=%d\nSAVE_MAX_MIN=60\nSTALL_MIN=%d\nPARTIAL_EVERY_MIN=30\nHOLD_MIN=40\n'
# `reload`: what the simulated card takes as a new image, which heals its fault. The first load is before the fault
# Read by small_payload.sh in the place of what is not here. @X@ is written by small()
HOOKS = r'''
GIT_MIN=100 SDK_MIN=100 GCC_MIN=60 IMAGE_MIN=10 XDMA_MIN=10 MEMORY_MIN=100 SHORT_MIN=100; CARD_S=1; END_BEFORE_MIN=@BEFORE@
export ROOT=@ROOT@; DEV=$ROOT/dev; mkdir -p $DEV
OPTIONS=(--root $ROOT --only @ONLY@ --stall-us 20000 --progress-s 0.01 --positions 3000 --call-s 0.05)
pages() { echo "no huge pages here"; }
[ "@SDK@" = real ] || { get_sdk() { :; }; build_sdk() { :; }; }
tool() { case "$1" in
  fpga-load-local-image) echo load >> $ROOT/loads; [ "@CASE@" != no-image ] || { echo "Error: (17) invalid-afi-id"; return 17; }; [ $(wc -l < $ROOT/loads) = 1 ] || touch $ROOT/reload; sleep 0.2;;
  fpga-describe-local-image) echo "AFI          0       $FNX_AGFI  loaded            0        ok               0       0x10052623"
     echo "AFIDEVICE    0       0x1d0f      $([ "@CASE@" = other-image ] && echo 0xf001 || echo 0xf010)      0000:34:00.0";; esac; }
driver() { [ "@CASE@" != no-driver ] || { echo "Couldn't build and install the XDMA driver!"; return 1; }; [ "@CASE@" = no-card ] || touch $DEV/xdma0_h2c_0 $DEV/xdma0_c2h_0; }
[ "@SDK@" = real ] && eval "real_$(declare -f build_run)" || real_build_run() { :; }
[ "@CASE@" = whole ] || [ "@CASE@" = memory ] || { memory_test() { :; }; short_test() { echo 'SMALL|short|skipped' >> $P/summary.txt; }; }
build_run() { real_build_run || return 1; [ ! -f "$RUN" ] || mv "$RUN" "$RUN.real"; cp @WRAPPER@ "$RUN"; }
'''
# small_run on the simulated card. Its minutes are of simulated time, half a real minute for each second: it gets other ones
WRAPPER = r'''#!/bin/bash
a=("$@"); for i in "${!a[@]}"; do [ "${a[i]}" != --minutes ] || { echo "${a[i+1]}" > @ROOT@/minutes; a[i+1]=@MINUTES@; }; done
export SMALL_BENCH_ROOT=@ROOT@ SMALL_BENCH=$([ "$1" = @IN@ ] && echo "@FAULT@")
[ "$1/@CASE@" != long/stuck ] || { trap 'echo "stuck: told to stop"; exit 1' TERM; echo "one line" >> "$FNX_OUT/progress.txt"; while :; do sleep 0.2; done; }
exec @SIM@ "${a[@]}"
'''


class Machine(test_aws.World):
    def small(self, case, expect, sdk='', only='early-0-2.0', minutes=1.0, run_max=150, stall=60, before=10, fault='', where='long', small_env=None):
        """one run of the machine; what is left in $FNX_OUT is in self.out_dir"""
        root = os.path.join(self.dir, 'card')
        os.makedirs(root, exist_ok=True)
        put = lambda text, **k: re.sub('@([A-Z]+)@', lambda m: str(k[m[1]]), text)                          # noqa: E731
        w, hooks = os.path.join(self.dir, 'wrapper'), os.path.join(self.dir, 'hooks')
        words = dict(CASE=case, ROOT=root, ONLY=only, SDK=sdk, BEFORE=before, MINUTES=minutes, FAULT=fault, IN=where, SIM=cl_build.board(), WRAPPER=w)
        with open(w, 'w') as f:
            f.write(put(WRAPPER, **words))
        os.chmod(w, 0o755)
        with open(hooks, 'w') as f:
            f.write(put(HOOKS, **words))
        self.create()
        self.console('FNX|START|now\n')
        self.run('launch.sh', ok=True, says='CORSA PARTITA', FNX_PAYLOAD=PAYLOAD, FNX_FILES=MORE, FNX_SPENDO='si', FNX_AGFI='agfi-0123456789abcdef0')
        kit = {} if not sdk else {'GIT_CONFIG_COUNT': '2', 'GIT_CONFIG_KEY_0': f'url.file://{os.environ["AWS_FPGA"]}.insteadOf', 'GIT_CONFIG_VALUE_0': 'https://github.com/aws/aws-fpga.git',
                                  'GIT_CONFIG_KEY_1': 'safe.directory', 'GIT_CONFIG_VALUE_1': '*'}
        test_aws.run_machine(self, expect, LIMITS % (run_max, stall), 1, FNX_SMALL_TEST=hooks, **kit, **(small_env or {}))
        self.out_dir = os.path.join(self.machine_dir, 'out')
        return self.lines

    def text(self, name):
        path = os.path.join(self.out_dir, name)
        return open(path).read() if os.path.exists(path) else ''

    def off(self, log='run.log'):
        """what the circuit says after small_run has ended, whatever small_run says"""
        ends = re.findall(r'^BENCH\|end\|.*', self.text(log), re.M)
        assert ends and all(x.startswith('BENCH|end|exchange stopped|0 writes after it|') for x in ends), (ends, self.text(log)[-2000:])

    def results(self):
        return [json.loads(x) for x in self.text('results.jsonl').splitlines()]


def whole(w):
    """from an empty folder: everything that the machine downloads, unpacks and builds; then a run to its own end"""
    w.small('whole', 'END|ok|salvato', sdk='real', only='random-3-2.0', minutes=0.12, run_max=500)
    for name in 'files pages sdk_files sdk program image driver card memory short'.split():
        assert f'FNX|prepare|{name}|codice=0|' in w.lines, w.lines
    assert 'warning' not in w.text('prepare/program.log'), w.text('prepare/program.log')
    real = os.path.join(w.machine_dir, 'small', 'small_run.real')
    p = subprocess.run([real, 'long', os.path.join(w.machine_dir, 'small', 'recordings')], capture_output=True, text=True)      # the one for the real card: it starts, and reads its options
    assert p.returncode == 3 and 'long wants --minutes' in p.stdout, p
    w.off()
    w.off('prepare/memory.log'), w.off('prepare/short.log')
    assert 'FNX|SMALL|long|OK' in w.lines and 'FNX|SMALL|short|OK' in w.lines and 'FNX|SMALL|memory|OK' in w.lines, w.lines
    assert re.search(r'FNX\|SMALL\|positions\|\d+ lines', w.lines) and re.search(r'FNX\|SMALL\|messages read again\|\d+', w.lines), w.lines
    assert abs(float(open(os.path.join(w.dir, 'card', 'minutes')).read()) - (500 - 10) / 60) < 0.001, 'the minutes that small_run gets'
    runs = w.results()
    assert {(x['recording'], x['first_run']) for x in runs} >= {('random-3-2.0', f) for f in (65527, 32759, 1)} and all(x['outcome'] == 'right' for x in runs), runs
    done = next(k for k in w.objects() if k.endswith('results.tar.gz'))
    with tarfile.open(test_aws.blob(w, done)) as t:
        assert {'out/summary.txt', 'out/results.jsonl', 'out/progress.txt', 'out/prepare/short.log', 'out/prepare/machine.txt'} <= set(t.getnames())
    data = open(w.aws + '/user-data.sh').read()
    return f'user data {len(data)} bytes, results {os.path.getsize(test_aws.blob(w, done))} bytes'


def stops_in_prepare(case, step, says):
    def test(w):
        w.small(case, 'END|ERRORE preparazione: code 1|salvato')
        assert f'FNX|prepare|{step}|codice=' in w.lines and says in w.lines and 'FNX|run|' not in w.lines, w.lines
        assert not w.processes_of_ours(), w.processes_of_ours()
        assert '== lspci -vvd 1d0f:' in w.text('prepare/machine.txt') and '== dmesg' in w.text('prepare/machine.txt'), 'what the machine was like is lost with it'
    return test


def no_agfi(w):
    w.create()
    out = os.path.join(w.dir, 'fnx', 'out')
    os.makedirs(out)
    p = subprocess.run(['bash', os.path.join(cl_build.LAB, 'small-cl', 'aws', 'small_payload.sh'), 'prepare'], capture_output=True, text=True,
                       env={**w.env, 'FNX_OUT': out, 'FNX_LOG': out + '/lines', 'FNX_CON': out + '/con'})
    assert p.returncode == 1 and 'manca FNX_AGFI' in open(out + '/con').read(), p


def stuck(w):
    """it writes no progress any more: stopped"""
    w.small('stuck', 'END|ERRORE ferma da 12 minuti|salvato', stall=12)
    assert 'stuck: told to stop' in w.text('run.log')


def stopped(w):
    """on_machine.sh stops it in the middle: the exchange is off in the circuit, the results are there"""
    w.small('stopped', 'END|tempo massimo|salvato', minutes=100, run_max=25)
    w.off()
    assert 'STOPPED BEFORE THE END, nothing wrong' in w.text('summary.txt') and 'FNX|SMALL|long|STOPPED' in w.lines, w.text('summary.txt') + w.lines
    assert w.results()[-1]['outcome'] == 'stopped', w.results()


def fails(w):
    """the clock of the cores is lost in the third run: written, the image is loaded again, the other recordings go on; the outcome is failed"""
    w.small('fails', 'END|ERRORE corsa: code 1|salvato', only='random-3-2', minutes=0.2, run_max=500, fault='clock=30')
    w.off()
    r = w.results()
    assert sum(x['outcome'] == 'WRONG' for x in r) == 1 and {x['recording'] for x in r if x['outcome'] == 'right'} == {'random-3-2.0', 'random-3-2.1'} and 'clock of the cores has been lost' in w.text('summary.txt'), (r, w.text('summary.txt'))
    assert 'agfi-0123456789abcdef0  loaded' in w.text('reload.log') and 'SMALL|images loaded again|1' in w.text('summary.txt'), w.text('reload.log')
    assert open(os.path.join(w.dir, 'card', 'loads')).read().count('load') == 2


def lost_in_prepare(w):
    """a word of the memories is wrong: no run"""
    w.small('memory', 'END|ERRORE preparazione: code 1|salvato', fault='mem_wire=14', where='memory')
    assert 'FNX|prepare|memory|codice=1|' in w.lines and 'FNX|prepare|short' not in w.lines, w.lines
    w.off('prepare/memory.log')


def archives(_w):
    """the archive of the sources is the one of this working copy (`whole` builds it); and the limits of the steps, as they are for the real machine, fit in those of on_machine.sh"""
    p = subprocess.run([sys.executable, os.path.join(cl_build.LAB, 'small-cl', 'aws', 'pack.py'), '--check'], capture_output=True, text=True)
    assert p.returncode == 0, p.stdout + p.stderr
    text = open(os.path.join(cl_build.LAB, 'small-cl', 'aws', 'small_payload.sh')).read()
    t = {k: int(v) for k, v in re.findall(r'\b([A-Z]+)_MIN=(\d+)', next(x for x in text.splitlines() if x.startswith('GIT_MIN=')))}
    prep = int(re.search(r'^PREP_MAX_MIN=(\d+)$', open(cl_build.lab('f2-exchange-prep', 'aws', 'limits.sh')).read(), re.M)[1])
    steps = sum(t[k] for k in ('GIT', 'SDK', 'GCC', 'PAGES', 'IMAGE', 'XDMA', 'MEMORY', 'SHORT')) + 2                       # and two short calls for the image
    assert steps + 4 <= prep, f'{steps} minutes for the steps and 4 for what is around them, more than {prep}'


def _ours(self):
    return {p: c for p, c in self.processes().items() if 'small_run' in c or 'wrapper' in c or cl_build.BUILD in c}


Machine.processes_of_ours = _ours
CASES = dict(archives=archives, no_agfi=no_agfi, whole=whole, stopped=stopped, fails=fails, stuck=stuck, memory=lost_in_prepare,
             image=stops_in_prepare('no-image', 'image', 'invalid-afi-id'), other_image=stops_in_prepare('other-image', 'image', 'no FPGA with the PCI number 0xf010'),
             driver=stops_in_prepare('no-driver', 'driver', "Couldn't build and install"), card=stops_in_prepare('no-card', 'card', 'the driver has not taken the card'))


def one(name):
    w, t = Machine(), time.time()
    try:
        said = CASES[name](w)
        left = w.processes_of_ours()
        assert not left, f'still there: {left}'
        return name, '', f'({time.time() - t:.0f} s) {said or ""}'
    except (AssertionError, subprocess.SubprocessError, OSError, StopIteration, IndexError) as e:
        return name, f'{type(e).__name__}: {str(e)[-3500:]}', ''
    finally:
        w.end()


def main():
    names = sys.argv[1:] or list(CASES)
    cl_build.board()
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get('JOBS', '4'))) as pool:
        for name, why, said in pool.map(one, names):
            bad += bool(why)
            print(f'NO {name}: {why}' if why else f'ok {name} {said}', flush=True)
    print(f'{len(names) - bad} of {len(names)} as they should be')
    return bool(bad)


if __name__ == '__main__':
    raise SystemExit(main())
