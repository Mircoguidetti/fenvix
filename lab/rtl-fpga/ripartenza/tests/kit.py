#!/usr/bin/env python3
"""run.sh against the fake AWS of f2-short-run (the real AWS CLI in front), and the user data it makes, on_machine.sh and the two Tcl files on a fake Vivado (tests/vivado.py).
No network, no cost.   FNX_AWSCLI=<venv with awscli==1.46.3> TCL_PYTHON=<python with tkinter> python3 tests/kit.py [part of the names of the tests...]"""
import concurrent.futures
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.realpath(__file__))
KIT, LAB = os.path.dirname(HERE), os.path.dirname(os.path.dirname(HERE))
ROOT = os.path.dirname(os.path.dirname(LAB))
SHORT = os.path.join(LAB, 'f2-short-run', 'tests')
SHA, TYPE = 'a' * 40, 'm7i.4xlarge'
DONE = 'FNX|START|x\nFNX|RISULTATO|b_fretta|x\nFNX|END|3min|done|rows=3|errors=0\n'
PRICE = '''
def GetProducts(st, p):
    need({f["Field"] for f in p["Filters"]} == {"regionCode", "instanceType", "operatingSystem", "tenancy", "preInstalledSw", "capacitystatus"}, "InvalidParameterException")
    d = {"unit": "Hrs", "pricePerUnit": {"USD": st.get("price", "0.8064000000")}}
    return {"FormatVersion": "aws_v1", "PriceList": [json.dumps({"terms": {"OnDemand": {"a": {"priceDimensions": {"b": d}}}}})] if st.get("price", 1) else []}


# ---------------------------------------------------------------- EC2
'''


SERVER = ''


class World:
    def __init__(self):
        self.dir = tempfile.mkdtemp(prefix='fnx-rip-')
        self.aws, self.home, self.bin, fake = (os.path.join(self.dir, d) for d in ('aws', 'home', 'bin', 'fake'))
        shutil.copytree(os.path.join(SHORT, 'bin'), os.path.join(fake, 'bin'))
        text = open(os.path.join(SHORT, 'fake_aws.py')).read()
        for old, new, n in (('"f2.6xlarge"', f'"{TYPE}"', 4), ('{"instance-state-name": "state"}', '{"instance-state-name": "state", "client-token": "token"}', 1),
                            ('        if m["token"] == p["ClientToken"]:\n', '        if m["token"] == p["ClientToken"]:\n            need(m["state"] != "terminated", "IdempotentInstanceTerminated")\n', 1),
                            ('\n# ---------------------------------------------------------------- EC2\n', PRICE, 1)):
            assert text.count(old) == n, old
            text = text.replace(old, new)
        open(os.path.join(fake, 'fake_aws.py'), 'w').write(text)
        c = os.path.join(fake, 'bin', 'curl')
        text, k = re.subn(r'^ROOT = .*$', f'ROOT = {ROOT!r}', open(c).read(), flags=re.M)
        assert k == 1
        open(c, 'w').write(text)
        os.makedirs(self.aws), os.makedirs(self.home), os.makedirs(self.bin)
        for name, body in {'shutdown': 'echo "shutdown $*" >> $FAKE_AWS/power', 'poweroff': ':', 'nohup': 'echo "nohup $*" >> $FAKE_AWS/power',
                           'vivado': f'exec "$TCL_PYTHON" {HERE}/vivado.py "$@"'}.items():
            open(os.path.join(self.bin, name), 'w').write('#!/bin/bash\n' + body + '\n')
            os.chmod(os.path.join(self.bin, name), 0o755)
        open(os.path.join(self.dir, 'settings64.sh'), 'w').write(f'export PATH={self.bin}:$PATH\n')
        self.env = {'PATH': f'{fake}/bin:{os.environ["PATH"]}', 'HOME': self.home, 'FAKE_AWS': self.aws, 'FAKE_SHA': SHA, 'FNX_SHA': SHA, 'FNX_WAIT_S': '60', 'LANG': 'C.UTF-8',
                    'FNX_AWSCLI': os.environ['FNX_AWSCLI'], 'TCL_PYTHON': os.environ['TCL_PYTHON'], 'FNX_SPENDO': 'si', 'FAKE_SERVER': SERVER}

    def console(self, text):
        open(os.path.join(self.aws, 'console'), 'w').write(text)

    def run(self, **env):
        with open(os.path.join(KIT, 'aws', 'run.sh')) as f:
            r = subprocess.run(['bash', '-s'], stdin=f, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**self.env, **env}, timeout=300, start_new_session=True)
        for bad in ('command not found', 'syntax error', 'unbound variable', 'TestFailed', 'Unknown options', 'Traceback', 'integer expression', 'No such file'):
            assert bad not in r.stdout, r.stdout
        return r.returncode, r.stdout

    def machine(self, **env):
        """The user data of the last launch, run here."""
        d = os.path.join(self.dir, 'machine')
        shutil.rmtree(d, ignore_errors=True)
        self.console('')
        subprocess.run(['bash', os.path.join(self.aws, 'user-data.sh')], timeout=200, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True,
                       env={**self.env, 'PATH': f'{self.bin}:{self.env["PATH"]}', 'FNX_DIR': d, 'FNX_CON': os.path.join(self.aws, 'console'),
                            'FNX_SETTINGS': os.path.join(self.dir, 'settings64.sh'), **env})
        text = open(os.path.join(self.aws, 'console')).read()
        rows = re.search(r'^FNX\|END\|.*rows=(\d+)', text, re.M)
        assert rows and int(rows[1]) == text.count('FNX|') == len(text.splitlines()), text
        for bad in ('command not found', 'syntax error', 'unbound variable', 'No such file', 'integer expression'):
            assert bad not in open(os.path.join(d, 'on_machine.log')).read(), open(os.path.join(d, 'on_machine.log')).read()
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


def launched():
    w = World()
    w.console(DONE)
    code, out = w.run()
    assert code == 0 and 'RISULTATI: completi' in out and 'CORSA PARTITA' in out and w.state()['serial'] == 1, out
    w.clean()
    return w, out


def whole():
    w, out = launched()
    assert 'al massimo 5.34 $ tasse' in out and 'al più tardi entro le' in out, out
    code, out = w.run()
    assert code == 0 and 'già stata fatta' in out and 'RISULTATI: completi' in out and w.state()['serial'] == 1, out
    text = w.machine()
    assert text.count('|completo=si|') == 3 and text.count('SOTTO 15 MINUTI') == 3 and 'ERRORE' not in text and text.count('FNX|TEMPO|') == 21 and 'errors=0' in text, text
    power = open(os.path.join(w.aws, 'power')).read()
    assert 'shutdown -h +300' in power and 'poweroff -f' in power and 'shutdown -h +120' in power, power
    w.console(text)
    return '\n'.join(text.splitlines())


def zones():
    w, _ = launched()
    text = w.machine(FAKE_VIVADO='refuse1')
    assert 'area_rifiutata|colonne 1-2' in text and 'area|colonne 5-6' in text and text.count('|completo=si|') == 3, text
    text = w.machine(FAKE_VIVADO='refuseall')
    assert text.count('area_rifiutata') == 3 and 'preparazione non riuscita' in text and '|base|rows=' in text and 'TEMPO' not in text and 'nessuna zona accettata' in text, text


def failures():
    w, _ = launched()
    text = w.machine(FAKE_VIVADO='nobit')
    assert text.count('completo=no') == 3 and 'no bitstream today' in text and text.count('|collega|') == 3 and 'SOTTO' not in text and text.count('fili collegati, manca il file per la scheda') == 3 and text.count('margine su 100 ns=61.250') == 4, text
    text = w.machine(FAKE_VIVADO='redo')
    assert text.count('completo=no') == 3 and 'cannot be made today' in text and 'SOTTO' not in text, text
    text = w.machine(FAKE_VIVADO='hang', FNX_MIN_S='0.03')
    assert 'tempo massimo finito' in text and 'preparazione non riuscita' in text, text


def changed_file():
    w, _ = launched()
    text = w.machine(FAKE_CHANGED='lab/rtl-fpga/ripartenza/base.tcl')
    assert 'mancante o diverso dal commit' in text and '|file|' in text, text


def refusals():
    for change, env, words in (({}, {'FNX_SPENDO': ''}, 'macchina a pagamento'), ({'price': '0.9'}, {}, 'oltre il tetto'), ({'price': ''}, {}, 'non letto'), ({'quota': True}, {}, 'servono 16 vCPU'),
                               ({'no_subscription': True}, {}, "manca l'abbonamento")):
        w = World()
        w.state(**change)
        code, out = w.run(**env)
        assert code and words in out and not w.state().get('machines'), (change, out)
    w = World()
    w.state(alarm_refused=True)
    code, out = w.run()
    assert code and 'macchina terminata' in out, out
    w.clean()
    w = World()
    w.console(DONE.replace('rows=3', 'rows=9'))
    assert 'INCOMPLETI, 3 righe su 9' in w.run()[1]
    w.clean()
    w = World()
    code, out = w.run(AWS_REGION='eu-south-1')
    assert code and 'N. Virginia' in out and not w.state(), out


def ceiling():
    """At most 3 machines in all, whatever is asked."""
    w, out = launched()
    for k in range(2, 6):
        last = open(os.path.join(w.home, '.fnx-ripartenza-last')).read().split()[0]
        code, out = w.run(FNX_ANCORA=last)
        assert w.state()['serial'] == min(k, 3) and (code == 0) == (k <= 3), out
    assert 'oltre il tetto' in out, out
    w.state(price='0.5')                                                      # cheaper: the money would allow a fourth one, the number of runs does not
    code, out = w.run(FNX_ANCORA=last)
    assert code and 'il massimo deciso è 3' in out and w.state()['serial'] == 3, out
    w.clean()


def forgotten():
    """The page closes at the launch and comes back when AWS has forgotten that machine: it was paid, so it counts, and nothing new starts without a word."""
    for sha in (SHA, 'b' * 40):
        w = World()
        w.console(DONE)
        w.run(FAKE_KILL=str(launch_call()))
        assert w.state()['serial'] == 1 and w.state()['log'][-1] == 'RunInstances', w.state()['log']
        w.state(machines={}, volumes={})
        os.utime(os.path.join(w.home, '.fnx-ripartenza-token'), (time.time() - 7200,) * 2)
        code, out = w.run(FNX_SHA=sha, FAKE_SHA=sha)
        assert code and w.state()['serial'] == 1 and 'si paga' in out, out
        code, out = w.run(FNX_SHA=sha, FAKE_SHA=sha)
        assert code == 0 and w.state()['serial'] == 2, out
        runs = open(os.path.join(w.home, '.fnx-ripartenza-runs')).read().split()
        assert len(runs) == 2, (sha, runs)


def launch_call():
    w = World()
    w.console(DONE)
    w.run()
    return max(k for k, x in enumerate(w.state()['log'], 1) if x == 'RunInstances')


def no_room():
    """Nothing was turned on: nothing is counted."""
    w = World()
    w.state(zones={'us-east-1a': 'no room'})
    code, out = w.run()
    assert code and 'nessuna zona ha posto' in out and not open(os.path.join(w.home, '.fnx-ripartenza-runs')).read(), out


def closed_page(part):
    """The page closes at each call to AWS; the same command again ends the work, with one machine in all, counted once."""
    w, _ = launched()
    calls = len(w.state()['log'])
    for k in range(1 + part, calls + 1, 4):
        w = World()
        w.console(DONE)
        w.run(FAKE_KILL=str(k))
        for _ in range(3):
            code, out = w.run()
            if code == 0:
                break
        assert code == 0 and 'RISULTATI: completi' in out and w.state()['serial'] == 1, (k, out)
        assert len(open(os.path.join(w.home, '.fnx-ripartenza-runs')).read().split()) == 1, k
        w.clean()
        shutil.rmtree(w.dir)
    return calls


def times():
    t = {k: int(v) for k, v in re.findall(r'^([A-Z_]+)=(\d+)$', open(os.path.join(KIT, 'aws', 'limits.sh')).read(), re.M)}
    assert t['FETCH_MIN'] + t['BASE_MIN'] + 3 * t['REDO_MIN'] + 60 <= t['CAP_MIN'] and t['CAP_MIN'] % 5 == 0, t       # at least an hour to read the results, whatever happens
    assert 'HOLD_MIN=%d' % t['HOLD_MIN'] in open(os.path.join(KIT, 'aws', 'on_machine.sh')).read()
    one = (t['MAX_CENTS_HOUR'] / 100 + .08 * 200 / 730 + .005) * (t['CAP_MIN'] + t['START_MAX_MIN']) / 60 * 1.22
    assert one * t['MAX_RUNS'] <= t['TOTAL_DOLLARS'] == 20, one
    return f'at the highest price accepted: {one:.2f} $ a run, {one * t["MAX_RUNS"]:.2f} $ in all'


if __name__ == '__main__':
    tests = [('times and money', times), ('whole', whole), ('zones refused', zones), ('failures on the machine', failures), ('file changed', changed_file), ('refusals', refusals), ('ceiling', ceiling), ('forgotten machine', forgotten), ('no room', no_room),
             *((f'page closed, part {k}', lambda k=k: closed_page(k)) for k in range(4))]
    tests = [x for x in tests if not sys.argv[1:] or any(a in x[0] for a in sys.argv[1:])]

    def one_test(test):
        name, f = test
        try:
            r = f()
            return True, f'ok    {name} ' + ('' if r is None else f'({r})' if isinstance(r, int) else '\n' + r)
        except Exception as e:
            return False, f'WRONG {name} {type(e).__name__} {str(e)[-2500:]}'
    first = World()                                                           # one process reads the CLI once, for all the tests
    SERVER = os.path.join(first.dir, 'server')
    server = subprocess.Popen([os.path.join(first.env['FNX_AWSCLI'], 'bin', 'python'), '-I', os.path.join(first.dir, 'fake', 'fake_aws.py'), '--serve', SERVER],
                              env={**first.env, 'AWS_ACCESS_KEY_ID': 'test', 'AWS_SECRET_ACCESS_KEY': 'test', 'HTTPS_PROXY': 'http://127.0.0.1:9'})
    for _ in range(300):
        if os.path.exists(SERVER) and server.poll() is None:
            break
        time.sleep(0.1)
    good = True
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        for ok, text in pool.map(one_test, tests):
            good &= ok
            print(text, flush=True)
    server.terminate()
    sys.exit(not good)
