#!/usr/bin/env python3
"""run.sh and on_machine.sh against the fake AWS of f2-short-run (the real AWS CLI in front) and a fake machine with trip on simulated FPGAs. No network, no cost.
  kit.py [part of the names of the tests...]            $TRIP_SIM: the program built by sim/build.sh; $FNX_AWSCLI: a venv with awscli==1.46.3; $AWS_FPGA: aws-fpga"""
import concurrent.futures
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.realpath(__file__))
KIT, LAB = os.path.dirname(HERE), os.path.dirname(os.path.dirname(HERE))
ROOT = os.path.dirname(os.path.dirname(LAB))
SHORT = os.path.join(LAB, 'f2-short-run', 'tests')
SHA, TYPES = 'a' * 40, {1: 'f2.6xlarge', 2: 'f2.12xlarge', 8: 'f2.48xlarge'}
AGFI = 'agfi-09d63a981b83fa3ea'
TOOLS = {'fpga-clear-local-image': ':', 'fpga-load-local-image': '[ "$2" = "${BAD_SLOT:-x}" ] || touch $FAKE_AWS/loaded-$2',
         'fpga-describe-local-image': f'[ -f $FAKE_AWS/loaded-$2 ] && echo "AFI $2 {AGFI} loaded 0 ok 0 0x10052623" || echo "AFI $2 none cleared 1 ok 0 0x10052623"\necho "AFIDEVICE $2 0x1d0f 0xf001 0000:3$2:00.0"'}
MACHINE = '''get_sdk() { ln -sfn "$AWS_FPGA" "$A"; }; build_tools() { :; }
MEASURE=$FAKE_TOOLS/misura; TRIP=$FAKE_TOOLS/trip; TOOLS=$FAKE_TOOLS; NODES=/nowhere
'''
GCC = '''[ -z "${NO_GCC:-}" ] || { echo "error: no gcc today"; exit 1; }
a=(); while [ $# -gt 0 ]; do case "$1" in -o) shift;; -l*|-L*) ;; *) a+=("$1");; esac; shift; done
exec /usr/bin/gcc -fsyntax-only -Werror "${a[@]}"'''

STUBS = {'gcc': GCC, 'shutdown': 'echo "shutdown $*" >> $FAKE_AWS/power', 'poweroff': ':', 'nohup': 'echo "nohup $*" >> $FAKE_AWS/power', 'sysctl': ':', 'setpci': 'touch $FAKE_AWS/bm-$2',
         'lspci': 'echo "NUMA node: 0"; [ -f $FAKE_AWS/bm-$2 ] && echo "Control: BusMaster+" || echo "Control: BusMaster-"'}

class World:
    def __init__(self, fpgas):
        self.n, self.dir = fpgas, tempfile.mkdtemp(prefix='fnx-trip-')
        self.aws, self.home, self.bin, tools, fake = (os.path.join(self.dir, d) for d in ('aws', 'home', 'bin', 'tools', 'fake'))
        shutil.copytree(os.path.join(SHORT, 'bin'), os.path.join(fake, 'bin'))
        text = open(os.path.join(SHORT, 'fake_aws.py')).read()
        assert text.count('"f2.6xlarge"') == 4
        for old, new in (('{"instance-state-name": "state"}', '{"instance-state-name": "state", "client-token": "token"}'),
                         ('        if m["token"] == p["ClientToken"]:\n', '        if m["token"] == p["ClientToken"]:\n            need(m["state"] != "terminated", "IdempotentInstanceTerminated")\n')):
            assert text.count(old) == 1
            text = text.replace(old, new)
        open(os.path.join(fake, 'fake_aws.py'), 'w').write(text.replace('"f2.6xlarge"', f'"{TYPES[fpgas]}"'))
        c = os.path.join(fake, 'bin', 'curl')
        text, k = re.subn(r'^ROOT = .*$', f'ROOT = {ROOT!r}', open(c).read(), flags=re.M)
        assert k == 1
        open(c, 'w').write(text)
        trip = 'n=8\nwhile [ $# -gt 0 ]; do [ "$1" = --boards ] && n=$2; [ "$1" = --load ] && l=--load; shift; done\nexec $TRIP_SIM --boards $n ${l:-} --samples 4 --inflight 1 --pairs $([ $n = 1 ] && echo 0-0 || echo 0-1)'
        for d, scripts in ((self.aws, {}), (self.home, {}), (self.bin, STUBS), (tools, {**TOOLS, 'misura': 'echo "FNX|M2|beat=1|n=5|p50=343|cicli"', 'trip': trip})):
            os.makedirs(d)
            for name, body in scripts.items():
                open(os.path.join(d, name), 'w').write('#!/bin/bash\n' + body + '\n')
                os.chmod(os.path.join(d, name), 0o755)
        open(os.path.join(self.dir, 'machine.sh'), 'w').write(MACHINE)
        self.env = {'PATH': f'{fake}/bin:{os.environ["PATH"]}', 'HOME': self.home, 'FAKE_AWS': self.aws, 'FAKE_SHA': SHA, 'FNX_SHA': SHA, 'FNX_WAIT_S': '60', 'LANG': 'C.UTF-8',
                    'FNX_AWSCLI': os.environ['FNX_AWSCLI'], 'AWS_FPGA': os.environ['AWS_FPGA'], 'FAKE_TOOLS': tools, 'TRIP_SIM': os.environ['TRIP_SIM'], 'FNX_FPGA': str(fpgas), 'FNX_SPENDO': 'si'}

    def console(self, text):
        open(os.path.join(self.aws, 'console'), 'w').write(text)

    def run(self, **env):
        with open(os.path.join(KIT, 'aws', 'run.sh')) as f:
            r = subprocess.run(['bash', '-s'], stdin=f, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**self.env, **env}, timeout=300, start_new_session=True)
        for bad in ('command not found', 'syntax error', 'unbound variable', 'TestFailed', 'Unknown options', 'Traceback', 'integer expression', 'No such file'):
            assert bad not in r.stdout, r.stdout
        return r.returncode, r.stdout

    def machine(self, **env):
        d = os.path.join(self.dir, 'machine')
        os.makedirs(d, exist_ok=True)
        self.console('')
        subprocess.run(['bash', os.path.join(self.aws, 'user-data.sh')], timeout=200, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True,
                       env={**self.env, 'PATH': f'{self.bin}:{self.env["PATH"]}', 'HOME': d, 'FNX_DIR': d, 'FNX_CON': os.path.join(self.aws, 'console'), 'FNX_TEST': os.path.join(self.dir, 'machine.sh'), **env})
        text = open(os.path.join(self.aws, 'console')).read()
        log = open(os.path.join(d, 'on_machine.log')).read()
        assert not re.search('command not found|syntax error|unbound variable', log), log
        end = re.search(r'^FNX\|END\|.*\|rows=(\d+)\|errors=(\d+)$', text, re.M)
        assert end and int(end[1]) == text.count('FNX|') and int(end[2]) == text.count('FNX|ERRORE'), text + log
        assert 'shutdown -h +60' in open(os.path.join(self.aws, 'power')).read()
        return text

    def state(self, **change):
        p = os.path.join(self.aws, 'state.json')
        s = json.load(open(p)) if os.path.exists(p) else {}
        if change:
            s.update(change)
            json.dump(s, open(p, 'w'))
        return s

    def clean(self):
        s = self.state()
        assert all(m['state'] == 'terminated' for m in s.get('machines', {}).values()) and not s.get('volumes') and not s.get('alarms'), s


DONE = 'FNX|START|x\nFNX|TRIP|same|0-0|p50=1\nFNX|END|3min|done|rows=3|errors=0\n'


def whole(n):
    """The command, the machine it makes (its own user data, run here), and the results."""
    w = World(n)
    w.console(DONE)
    code, out = w.run()
    assert code == 0 and 'RISULTATI: completi' in out and 'CORSA PARTITA' in out and w.state()['serial'] == 1, out
    w.clean()
    code, out = w.run()                                                       # pasted once more: the same results, no new machine
    assert code == 0 and 'già stata fatta' in out and 'RISULTATI: completi' in out and w.state()['serial'] == 1, out
    text = w.machine()
    kind = 'same' if n == 1 else 'pair'
    assert f'FNX|TRIP|{kind}|0-' in text and 'ERRORE' not in text and text.count('FNX|immagine|') == n and 'FNX|M2|' in text, text
    bad = w.machine(BAD_SLOT=str(n - 1)) if not [os.unlink(os.path.join(w.aws, f)) for f in os.listdir(w.aws) if f.startswith('loaded')] is None else ''
    assert 'immagine non caricata' in bad and '|image|' in bad and 'TRIP|start' not in bad, bad
    assert 'trip non compilato' in w.machine(NO_GCC='1')


def no_yes():
    w = World(2)
    code, out = w.run(FNX_SPENDO='')
    assert code and 'RunInstances' not in w.state().get('log', []) and '1.87 euro' in out and '5.62 euro' in out, out


def quota():
    w = World(2)
    w.state(quota=True)
    code, out = w.run()
    assert code and 'servono 48 vCPU' in out and not w.state()['machines'], out


def no_alarm():
    w = World(1)
    w.state(alarm_refused=True)
    code, out = w.run()
    assert code and 'macchina terminata' in out, out
    w.clean()


def missing_rows():
    w = World(1)
    w.console(DONE.replace('rows=3', 'rows=9'))
    code, out = w.run()
    assert 'INCOMPLETI, 3 righe su 9' in out, out
    w.clean()


def closed_page(part):
    """The page closes at each call to AWS; the same command again ends the work, with one machine at most in all."""
    w = World(1)
    w.console(DONE)
    w.run()
    calls = len(w.state()['log'])

    def one(k):
        w = World(1)
        w.console(DONE)
        w.run(FAKE_KILL=str(k))
        for _ in range(3):
            code, out = w.run()
            if code == 0:
                break
        assert code == 0 and 'RISULTATI: completi' in out and w.state()['serial'] == 1, (k, w.state()['serial'], out)
        w.clean()
        shutil.rmtree(w.dir)
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        list(pool.map(one, range(1 + part, calls + 1, 4)))
    return calls


def once_more():
    """A new run only if asked for; a machine that AWS has already forgotten is not an error."""
    w = World(1)
    w.console(DONE)
    w.run()
    old = open(os.path.join(w.home, '.fnx-trip-last-1')).read().split()[0]
    assert f'FNX_ANCORA={old}' in w.run()[1]
    w.run(FNX_ANCORA=old, FAKE_KILL='GetConsoleOutput')
    s = w.state()
    assert s['serial'] == 2, s
    for m in s['machines'].values():                                          # the page closes, the machine ends by itself, and the same command comes again
        m['state'] = 'terminated'
    w.state(machines=s['machines'], volumes={})
    code, out = w.run(FNX_ANCORA=old)
    assert code == 0 and 'già stata fatta' in out and w.state()['serial'] == 2, out
    w.clean()
    w.state(machines={})
    code, out = w.run()
    assert code == 0 and 'già stata fatta' in out and 'RISULTATI: completi' in out, out


def early_close():
    """The page closes before any result is in and the machine ends by itself: the same command still finds the results."""
    w = World(1)
    w.run(FAKE_KILL='GetConsoleOutput')
    assert w.state()['serial'] == 1
    w.console(DONE)
    s = w.state()
    for m in s['machines'].values():
        m['state'] = 'terminated'
    w.state(machines=s['machines'], volumes={})
    code, out = w.run()
    assert code == 0 and 'già stata fatta' in out and 'RISULTATI: completi' in out and w.state()['serial'] == 1, out
    w.clean()


def closed_at_launch():
    """The page closes just after the machine is on, before its name is saved."""
    w = World(1)
    w.console(DONE)
    w.run(FAKE_KILL='12')
    s = w.state()
    assert s['serial'] == 1 and s['log'][-1] == 'RunInstances' and '-us-east-1b' in list(s['machines'].values())[0]['token'], s
    code, out = w.run()                                                       # found by its tag
    assert code == 0 and w.state()['serial'] == 1, out
    code, out = w.run(FNX_ANCORA=list(s['machines'])[0])                                        # and the next one is really new
    assert code == 0 and w.state()['serial'] == 2, out
    w = World(1)
    w.console(DONE)
    w.run(FAKE_KILL='12')
    s = w.state()
    for m in s['machines'].values():                                          # AWS does not list it yet, and there is room in a zone that comes first
        m['tags'] = {}
    w.state(machines=s['machines'], zones={z: 'room' for z in s['zones']})
    code, out = w.run()
    assert code == 0 and w.state()['serial'] == 1, out
    w.clean()
    old = list(w.state()['machines'])[0]                                      # a paid repeat, closed at the launch, then the plain command: the results of the new machine, not the old ones
    calls = len(w.state()['log'])
    w.run(FNX_ANCORA=old, FAKE_KILL=str(calls + 10))
    s = w.state()
    assert s['serial'] == 2 and s['log'][-1] == 'RunInstances', s['log'][calls:]
    new = [m for m in s['machines'] if m != old][0]
    s['machines'][new]['tags'] = {}
    w.state(machines=s['machines'])
    code, out = w.run()
    assert code == 0 and new in out and old not in out and w.state()['serial'] == 2, out
    w.clean()


def listed_late():
    """The page closes at the launch and the command comes back at once, from another commit, while AWS does not list the machine yet: a minute later it does."""
    w = World(1)
    w.console(DONE)
    w.run(FAKE_KILL='12')
    s = w.state()
    m = list(s['machines'].values())[0]
    json.dump(m['tags'], open(os.path.join(w.aws, 'late'), 'w'))
    m['tags'] = {}
    w.state(machines=s['machines'])
    sleep = os.path.join(w.dir, 'fake', 'bin', 'sleep')
    body = open(sleep).read()
    open(sleep, 'w').write(body + '''[ ! -f $FAKE_AWS/late ] || { python3 - <<'P'
import json, os
d = os.environ['FAKE_AWS']; s = json.load(open(d + '/state.json'))
list(s['machines'].values())[0]['tags'] = json.load(open(d + '/late'))
json.dump(s, open(d + '/state.json', 'w')); os.unlink(d + '/late')
P
}
''')
    code, out = w.run(FNX_SHA='b' * 40, FAKE_SHA='b' * 40)
    assert code == 0 and 'riprendo la macchina' in out and w.state()['serial'] == 1, out
    w.clean()


def ended_at_launch():
    """The page closes at the launch and comes back when that machine has already ended: its results, and no new machine."""
    w = World(1)
    w.console(DONE)
    w.run(FAKE_KILL='12')
    s = w.state()
    for m in s['machines'].values():
        m['state'] = 'terminated'
    w.state(machines=s['machines'], volumes={})
    code, out = w.run(FNX_SHA='b' * 40, FAKE_SHA='b' * 40)                    # even from another commit
    assert code == 0 and 'già stata fatta' in out and 'RISULTATI: completi' in out and w.state()['serial'] == 1, out
    w.clean()


def missed_answer():
    """AWS does not answer once while the machine works: the wait goes on. If it never answers again, it says so and stops waiting."""
    w = World(1)
    w.console('FNX|START|x\n')
    code, out = w.run(FAKE_FAIL='DescribeInstances:4:InvalidInstanceID.NotFound', FNX_WAIT_S='600')
    assert w.state()['fired'] == 1 and 'INCOMPLETI' in out and 'non risponde' not in out, out
    w.clean()
    w = World(1)
    w.console('FNX|START|x\n')
    code, out = w.run(FAKE_FAIL=','.join(f'DescribeInstances:{k}:InvalidInstanceID.NotFound' for k in range(4, 40)))
    assert w.state()['serial'] == 1 and code and 'AWS non risponde' in out and 'rilancia lo stesso comando' in out, out


def other_run():
    """The machine of another run is on: this command does not take it as its own, and turns on nothing."""
    w = World(1)
    w.run(FAKE_KILL='GetConsoleOutput')
    code, out = w.run(FNX_FPGA='2')
    assert code and "di un'altra corsa" in out and w.state()['serial'] == 1 and not os.path.exists(os.path.join(w.home, '.fnx-trip-last-2')), out


def changed_file():
    w = World(1)
    w.console(DONE)
    w.run()
    text = w.machine(FAKE_CHANGED='lab/rtl-fpga/fpga-trip/trip.c')
    assert 'mancante o diverso dal commit' in text and '|file|' in text, text


def times():
    t = dict(re.findall(r'^([A-Z_]+)=(\d+)$', open(os.path.join(KIT, 'aws', 'limits.sh')).read(), re.M))
    t = {k: int(v) for k, v in t.items()}
    steps = t['FETCH_MIN'] + t['GIT_MIN'] + t['SDK_MIN'] + 2 * t['GCC_MIN'] + 2 * 8 * t['IMAGE_MIN'] + t['MEASURE_MIN'] + t['TRIP_MIN']
    assert steps + 5 <= t['CAP_MIN'], steps
    a = subprocess.run([sys.executable, 'cost.py'], cwd=os.path.join(KIT, 'aws'), capture_output=True, text=True).stdout
    b = subprocess.run(['awk', '-F=', '-f', 'cost.awk', 'limits.sh'], cwd=os.path.join(KIT, 'aws'), capture_output=True, text=True).stdout
    assert a == b and a.count('\n') == 6
    return a


if __name__ == '__main__':
    tests = (('times and cost, two ways', times), ('1 FPGA, whole', lambda: whole(1)), ('2 FPGAs, whole', lambda: whole(2)), ('8 FPGAs, whole', lambda: whole(8)), ('no yes, no spending', no_yes),
                    ('quota too small', quota), ('alarm refused', no_alarm), ('rows lost', missing_rows), ('once more', once_more), ('page closed early', early_close), ('another run on', other_run), ('answer missed', missed_answer), ('page closed at launch', closed_at_launch), ('machine listed late', listed_late), ('machine ended after the launch', ended_at_launch), ('file changed', changed_file), *((f'page closed, part {k}', lambda k=k: closed_page(k)) for k in range(4)))
    tests = [x for x in tests if not sys.argv[1:] or any(a in x[0] for a in sys.argv[1:])]

    def one_test(test):
        name, f = test
        try:
            r = f()
            return True, f'ok    {name} ' + ('' if r is None else f'({r})' if isinstance(r, int) else '\n' + r.rstrip())
        except Exception as e:
            return False, f'WRONG {name} {type(e).__name__} {str(e)[-1800:]}'
    good = True
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        for ok, text in pool.map(one_test, tests):
            good &= ok
            print(text, flush=True)
    sys.exit(not good)
