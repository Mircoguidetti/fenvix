#!/usr/bin/env python3
"""Tests of the second short run: a fake AWS behind the real AWS CLI and a fake machine. No network, no account, no cost.
  run_tests.py [name ...] [--sweep] [--network] [--processes 4] [--save]       a name is a test, or the start of its name
Before: `source` the ambiente.sh of lab/rtl-fpga/installa.sh; $AWS_FPGA: aws-fpga at commit c0671419 with its SDK built (default /home/claude/ext/aws-fpga);
$FNX_AWSCLI: a venv with awscli==1.46.3 (default /home/claude/ext/awscli); $MISURA_FINTA: what fase3a/banco/costruisci.sh prints.
--sweep: collect.sh is killed at each of its calls to AWS, or gets an error there, and is run again until it ends: with a good alarm the verdict must be
RIUSCITA, with a dead one never; and nothing may be left. The same after launch.sh is killed at each of its calls. --network: also one test that downloads aws-fpga from GitHub. --save: writes results/tests.txt."""
import argparse
import atexit
import fcntl
import concurrent.futures
import glob
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time

HERE = os.path.dirname(os.path.realpath(__file__))
KIT = os.path.dirname(HERE)
LAB = os.path.dirname(KIT)
ROOT = os.path.dirname(os.path.dirname(LAB))
AWS_FPGA = os.environ.get('AWS_FPGA', '/home/claude/ext/aws-fpga')
AWSCLI = os.environ.get('FNX_AWSCLI', '/home/claude/ext/awscli')
FINTA = os.environ.get('MISURA_FINTA', '/tmp/fnx-3a-short/misura_finta')
P = 'lab/rtl-fpga/f2-short-run'
SHA = 'a' * 40
SERVER = os.path.join(tempfile.mkdtemp(prefix='fnx-server-'), 'aws')             # one copy of the CLI already in memory: about ten times faster
ALLOWED = {'DescribeImages', 'DescribeVpcs', 'DescribeSubnets', 'DescribeInstanceTypeOfferings', 'DescribeInstances', 'GetRole', 'CreateServiceLinkedRole', 'RunInstances', 'PutMetricAlarm',
           'DescribeAlarms', 'GetConsoleOutput', 'TerminateInstances', 'DeleteAlarms', 'DescribeVolumes', 'GetMetricStatistics', 'DescribeAlarmHistory', 'SetAlarmState'}
STUBS = {
    'shutdown': 'echo "shutdown $*" >> $FAKE_AWS/power', 'poweroff': 'echo "poweroff $*" >> $FAKE_AWS/power', 'sysctl': 'echo "sysctl $*" >> $FAKE_AWS/power',
    'lsmod': '[ -f $FAKE_AWS/fpga/xdma_ok ] && echo "xdma 86016 0"; exit 0', 'setpci': 'touch $FAKE_AWS/fpga/bm',
    'lspci': 'echo "NUMA node: 0"; [ -f $FAKE_AWS/fpga/bm ] && echo "Control: BusMaster+" || echo "Control: BusMaster-"',
    'nohup': 'echo "nohup $*" >> $FAKE_AWS/power'}
TOOLS = {
    'fpga-load-local-image': '[ -f $FAKE_AWS/fpga/no_image ] && exit 1\nwhile [ $# -gt 0 ]; do [ "$1" = -I ] && echo $2 > $FAKE_AWS/fpga/image; shift; done; rm -f $FAKE_AWS/fpga/bm',
    'fpga-clear-local-image': 'rm -f $FAKE_AWS/fpga/image',
    'fpga-describe-local-image': '''A=$(cat $FAKE_AWS/fpga/image 2>/dev/null || echo none)
case $A in agfi-09d63a981b83fa3ea) I=0xf001;; agfi-0925b211f5a81b071) I=0xf002;; *) I=0x9048;; esac
echo "Type  FpgaImageSlot  FpgaImageId"
[ $A = none ] && echo "AFI 0 none cleared 1 ok 0 0x10052623" || echo "AFI 0 $A loaded 0 ok 0 0x10052623"
echo "AFIDEVICE 0 0x1d0f $I 0000:34:00.0"''',
    'misura': '''echo "$*" >> $FAKE_AWS/fpga/calls
[ -f $FAKE_AWS/fpga/hang ] && case "$*" in *$(cat $FAKE_AWS/fpga/hang)*) echo "FNX|INIZIO_MISURA|finta"; /usr/bin/sleep 1000;; esac
[ -f $FAKE_AWS/fpga/pcim_broken ] && case "$*" in *0x1100*) ;; *M1*) export FNX_GUASTO=slverr;; esac
case "$*" in *0x1100*) export FNX_FINTA_SDE=1;; esac
[ -f $FAKE_AWS/fpga/xdma_ok ] || export FNX_SENZA_DMA=1
FNX_GIRI_BARRIERA=20 exec $MISURA_FINTA --campioni 5 "$@"'''}


class World:
    """One account of the fake AWS, one CloudShell, at most one machine."""
    def __init__(self, copy=None):
        self.dir = tempfile.mkdtemp(prefix='fnx-short-')
        if copy:
            shutil.copytree(copy.dir, self.dir, symlinks=True, dirs_exist_ok=True)
        self.aws, self.home, self.bin, tools = (os.path.join(self.dir, d) for d in ('aws', 'home', 'bin', 'tools'))
        for d, scripts in ((self.aws, {}), (self.home, {}), (os.path.join(self.aws, 'fpga'), {}), (self.bin, STUBS), (tools, TOOLS)):
            os.makedirs(d, exist_ok=True)
            for n, text in scripts.items():
                open(os.path.join(d, n), 'w').write('#!/bin/bash\n' + text + '\n')
                os.chmod(os.path.join(d, n), 0o755)
        if not os.path.lexists(os.path.join(self.bin, 'aws')):
            os.symlink(os.path.join(AWSCLI, 'bin', 'aws'), os.path.join(self.bin, 'aws'))            # the machine: the real CLI, without credentials
        self.env = {'PATH': f'{HERE}/bin:{os.environ["PATH"]}', 'HOME': self.home, 'FNX_AWSCLI': AWSCLI, 'FAKE_AWS': self.aws, 'FAKE_SHA': SHA, 'FNX_SHA': SHA, 'FNX_WAIT_S': '120',
                    'LANG': 'C.UTF-8', 'AWS_FPGA': AWS_FPGA, 'FAKE_SERVER': SERVER, 'MISURA_FINTA': FINTA, 'FAKE_TOOLS': tools}

    def end(self):
        for p in glob.glob('/proc/[0-9]*'):                                   # what this test has left running
            try:
                if os.fsencode(self.dir + '/') in open(p + '/environ', 'rb').read():
                    os.kill(int(p[6:]), signal.SIGKILL)
            except (OSError, ProcessLookupError):
                pass
        shutil.rmtree(self.dir, ignore_errors=True)

    def run(self, name, ok=None, says=(), **env):
        """The way Mirco runs it: the script arrives on the standard input."""
        with open(os.path.join(KIT, 'aws', name)) as f:
            r = subprocess.run(['bash', '-s'], stdin=f, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**self.env, **env}, timeout=400, start_new_session=True)
        self.out = r.stdout
        for bad in ('command not found', 'syntax error', 'unbound variable', 'TestFailed', 'Unknown options', 'Traceback', 'integer expression', 'No such file'):
            assert bad not in self.out, f'{name}: "{bad}" in\n{self.out}'
        assert ok is None or (r.returncode == 0) == ok, f'{name}: exit code {r.returncode}\n{self.out}'
        for s in [says] if isinstance(says, str) else says:
            assert s in self.out, f'{name}: "{s}" missing in\n{self.out}'
        assert set(self.state().get('log', [])) <= ALLOWED, f'calls nobody asked for: {set(self.state()["log"]) - ALLOWED}'
        return r.returncode

    def launch(self, ok=True, says='CORSA PARTITA', machine=True, **env):
        """launch.sh; the console says START as soon as the machine is on (machine=False: the user data never starts)."""
        if machine:
            open(os.path.join(self.aws, 'console'), 'w').write('boot\nFNX|START|x\n')
        return self.run('launch.sh', ok, says, FNX_SPENDO='si', **env)

    def machine(self, extra='', **env):
        """The machine runs its user data, as it is."""
        d, con = os.path.join(self.dir, 'machine'), os.path.join(self.aws, 'console')
        os.makedirs(d, exist_ok=True)
        open(con, 'w').write('boot\n')
        subprocess.run(['bash', os.path.join(self.aws, 'user-data.sh')], timeout=300, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True, env={
            **self.env, 'PATH': f'{self.bin}:{HERE}/bin:{os.environ["PATH"]}', 'HOME': d, 'FNX_DIR': d, 'FNX_CON': con, 'FNX_TEST': os.path.join(HERE, 'machine.sh'), 'MACHINE_EXTRA': extra, **env})
        self.lines = [x for x in open(con).read().splitlines() if x.startswith('FNX|')]
        text = '\n'.join(self.lines)
        end = re.search(r'^FNX\|END\|.*\|rows=(\d+)\|errors=(\d+)\|off=(\d+)$', text, re.M)
        assert end and int(end[1]) == len(self.lines) and int(end[2]) == text.count('FNX|ERRORE'), f'the control line is wrong:\n{text}'
        assert not re.search('command not found|syntax error|unbound variable', open(os.path.join(d, 'on_machine.log')).read()) if os.path.exists(os.path.join(d, 'on_machine.log')) else True
        return text

    def quick(self):
        """A run that has ended, without running the machine."""
        rows = [x for x in open(os.path.join(LAB, 'fase3a', 'risultati', 'corsa-21-12.txt')).read().splitlines() if x.startswith('FNX|M')]
        rows = ['FNX|START|x', *rows]
        open(os.path.join(self.aws, 'console'), 'w').write('\n'.join(['boot', *rows, f'FNX|END|3min|pcim=si|rows={len(rows) + 1}|errors=0|off={int(self.now()) + 5400}']) + '\n')

    def now(self):
        try:
            return time.time() + float(open(os.path.join(self.aws, 'clock')).read())
        except FileNotFoundError:
            return time.time()

    def wait(self, minutes):
        c = self.now() - time.time() + minutes * 60
        open(os.path.join(self.aws, 'clock'), 'w').write(str(int(c)))

    def state(self, **change):
        path = os.path.join(self.aws, 'state.json')
        s = json.load(open(path)) if os.path.exists(path) else {}
        if change:
            s.update(change)
            json.dump(s, open(path, 'w'))
        return s

    def file(self, name):
        f = glob.glob(os.path.join(self.home, 'fnx-short-i-*', name))
        return open(f[0]).read().strip() if f else ''

    def fpga(self, name, text=''):
        open(os.path.join(self.aws, 'fpga', name), 'w').write(text)

    def nothing_left(self):
        s = self.state()
        left = [i for i, m in s['machines'].items() if m['state'] != 'terminated'], list(s['alarms']), list(s['volumes'])
        assert left == ([], [], []), f'left in the account: {left}\n{self.out}'


LAUNCHED = []                                                                 # one launch, copied by every test that starts after it
LOCK = threading.Lock()


def finished(**change):
    """A world where the run has ended, ready for collect.sh."""
    with LOCK:
        if not LAUNCHED:
            w = World()
            w.launch()
            w.quick()
            w.wait(10)
            LAUNCHED.append(w)
            atexit.register(w.end)
    w = World(LAUNCHED[0])
    if change:
        w.state(**change)
    return w


def verdict(w, start, calls=1):
    v = w.file('verdict')
    assert v.startswith(start), f'verdict: "{v}", expected "{start}"\n{w.out}'
    assert f"PROVA DELL'ALLARME: {v}" in w.out, w.out
    assert w.state().get('firings', 0) == calls, f'fired {w.state().get("firings", 0)} times\n{w.out}'


# ------------------------------------------------------------------ the whole turn
def test_whole_turn():
    w = World()
    w.launch(says=['CORSA PARTITA', 'si possono perdere anche i risultati', 'us-east-1a: nessun posto', 'us-east-1b: accesa', 'massimo: 135 min, 5.10 euro', 'NON DOPO LE'])
    text = w.machine()
    for s in ('|f2.6xlarge|commit=aaaaaaaaaaaa', 'file|21 file al commit', 'M8|thread=8', 'M6|bar4_scrivi4K', 'M5|', 'M1|beat=64', 'M2|beat=64', 'M3|in_volo=32', 'M4|', 'M7|c2h', 'BusMaster-|', 'ora BusMaster+',
              'checksum-sha256=si', 'PAGINE|codice=0|riservate=9', 'FINTE|prova delle pagine: codice=0|programmi host: codice=0', '|pcim=si|'):
        assert s in text, f'"{s}" missing in\n{text}'
    assert 'ERRORE' not in text, text
    assert text.count('BARRIERA|tipo=attiva|thread=8|barriere=20|') == text.count('BARRIERA|tipo=pthread|thread=8|barriere=20|') == 3, text
    assert open(os.path.join(w.aws, 'fpga', 'calls')).read().splitlines() == ['--solo M8,M6', '--solo M5,M1,M2,M3,M4', '--solo M7'], 'not the calls of December 21'
    power = open(os.path.join(w.aws, 'power')).read()
    assert 'shutdown -h +120' in power and 'poweroff -f' in power and 'sleep 7200' in power and power.count('shutdown') == 2 and 'shutdown -h +90' in power, power
    assert power.index('nr_hugepages=8') < power.index('nr_hugepages=0'), power
    w.wait(10)
    w.run('collect.sh', True, ['risultati completi', 'RISULTATI: completi', 'Non resta niente acceso', 'STORIA', 'Client.UserInitiatedShutdown'])
    verdict(w, 'RIUSCITA')
    assert w.state()['results_safe'], 'the alarm was fired before the results were safe'
    w.nothing_left()
    calls = len(w.state()['log'])
    w.run('collect.sh', True, ['nessuna macchina da raccogliere', "testo dell'ultima raccolta", '/report.txt'])
    assert "PROVA DELL'ALLARME: RIUSCITA" in w.file('report.txt') and 'FNX|M7|c2h' in w.file('report.txt')
    assert w.state()['log'][calls:].count('SetAlarmState') == 0
    r = subprocess.run([sys.executable, os.path.join(KIT, 'compare.py'), glob.glob(w.home + '/fnx-short-i-*/results.txt')[0]], capture_output=True, text=True).stdout
    assert 'mancanti 0' in r and 'strada diretta da' in r, r
    w.end()


# ------------------------------------------------------------------ launch.sh
def test_launch_price_first():
    w = World()
    w.run('launch.sh', False, ['caso tipico: 60 min, 2.27 euro', 'massimo: 135 min, 5.10 euro', 'FNX_SPENDO=si'])
    assert not w.state().get('log'), 'it talked to AWS before the yes'
    w.end()


def test_launch_no_room():
    w = World()
    w.state(zones={'us-east-1a': 'no', 'us-east-1b': 'no'})
    w.launch(False, 'nessuna zona ha posto')
    assert not w.state()['machines']
    w.end()


def test_launch_refusals():
    for change, says in (({'quota': 1, 'zones': {'us-east-1a': 'room'}}, 'quota delle macchine F'), ({'no_subscription': 1}, 'Marketplace')):
        w = World()
        w.state(**change)
        w.launch(False, says)
        assert not w.state()['machines']
        w.end()


def test_launch_role():
    w = World()
    w.state(service_role=False)
    w.launch(says=['ruolo di servizio per l\'allarme: creato', 'CORSA PARTITA'])
    assert [v['tags'] for v in w.state()['volumes'].values()] == [{'fnx-prova': 'f2-short-run'}], 'collect.sh would not see the disk'
    w.end()


def test_launch_twice():
    w = World()
    w.launch()
    w.launch(False, "c'è già una nostra macchina")
    assert len(w.state()['machines']) == 1
    w.end()


def test_launch_lost_answer():
    w = World()
    w.launch(FAKE_FAIL='RunInstances:4:InternalError:after')                  # 1, 2: first zone; 3: dry run; 4: the real one
    assert len(w.state()['machines']) == 1 and w.state()['fired'] == 1, w.out
    w.end()
    w = World()
    w.launch(says=["la macchina c'è", 'CORSA PARTITA'], FAKE_FAIL='RunInstances:4:InternalError:after,RunInstances:5:InternalError,RunInstances:6:InternalError,RunInstances:7:InternalError')
    assert len(w.state()['machines']) == len(w.state()['alarms']) == 1
    w.end()


def test_launch_alarm_refused():
    w = World()
    w.state(alarm_refused=1)
    w.launch(False, 'allarme non creato')
    w.nothing_left()
    w.end()


def test_launch_never_starts():
    w = World()
    w.launch(False, ['non è partita in 15 min', 'macchina terminata'], machine=False)
    w.nothing_left()
    w.run('collect.sh', True, "PROVA DELL'ALLARME: NON FATTA: la corsa non è mai partita")
    w.end()
    w = World()                                                               # and the termination does not work: the alarm stays
    w.state(immortal=1)
    w.launch(False, 'terminazione NON confermata', machine=False)
    assert w.state()['alarms']
    w.end()


def test_launch_silent_console():
    """AWS never gives the console: we do not know whether it started, so it stays on."""
    w = World()
    w.launch(False, ['AWS non risponde: non so se la corsa è partita', 'collect.sh'], FAKE_FAIL='GetConsoleOutput:*:InternalError')
    assert 'TerminateInstances' not in w.state()['log'] and w.state()['alarms']
    w.end()


def test_launch_missing_file():
    w = World()
    w.launch(False, 'ERRORE', FAKE_SHA='b' * 40)
    assert not w.state().get('machines')
    w.end()


# ------------------------------------------------------------------ on_machine.sh
def one_machine(extra='', wants=(), never=(), **files):
    w = World()
    w.launch()
    for n, t in files.items():
        w.fpga(n, t)
    text = w.machine(extra)
    for s in wants:
        assert s in text, f'"{s}" missing in\n{text}'
    for s in never:
        assert s not in text, f'"{s}" in\n{text}'
    return w


NEW = ('BARRIERA|tipo=attiva', 'AWSCLI|', 'PAGINE|codice=0', 'FINTE|prova delle pagine: codice=0')


def test_machine_changed_file():
    w = World()
    w.launch()
    f = 'lab/rtl-fpga/fase3a/misura/misura.c'
    text = w.machine(FAKE_CHANGED=f)
    assert f'ERRORE|file {f} mancante o diverso dal commit' in text and '|file|rows=' in text and 'immagine|' not in text, text
    text = w.machine(FAKE_CHANGED=P + '/aws/on_machine.sh')
    assert 'on_machine.sh mancante o diverso' in text, text
    w.wait(40)                                                                # launch.sh said within 60 minutes
    w.run('collect.sh', True, ['mancante o diverso', '1 errori'])
    verdict(w, 'RIUSCITA')
    w.nothing_left()
    w.end()


def test_machine_measure_hangs():
    one_machine('MEASURE_MIN=1; MIN_S=5', ['ERRORE|misura fermata dopo 1 min|--solo M5', 'M8|thread=8', 'M7|c2h', *NEW, 'pcim=no'], hang='M5,M1').end()


def test_machine_pcim_broken():
    one_machine('', ['riprova|tentativo 2', 'agfi-0925b211f5a81b071', 'M1|beat=64', 'M7|c2h', *NEW, 'pcim=no'], pcim_broken='').end()


def test_machine_no_image():
    one_machine('', ['ERRORE|immagine', 'salto|M7', *NEW], ['INIZIO_MISURA'], no_image='').end()


def test_machine_no_network():
    one_machine('', ['ERRORE|aws-fpga non scaricato', 'BARRIERA|tipo=attiva', 'AWSCLI|', 'PAGINE|codice=0', 'ERRORE|FPGA finte non compilate', 'ERRORE|programmi host'], ['INIZIO_MISURA'], no_network='').end()


def test_machine_two_nodes():
    w = one_machine('mkdir -p $NODES/node1; echo 0 > $NODES/node1/cpulist; numactl() { :; }; MEASURE_ALT=1; printf "#!/bin/bash\\necho \\$1 \\$2 >> $FAKE_AWS/power\\nshift 2\\nexec \\"\\$@\\"\\n" > $D/numactl; chmod +x $D/numactl; PATH=$D:$PATH',
                    ['M9|altro_nodo|fpga sul nodo 0, buffer sul nodo 1', 'M1_ALTRO|beat=1', *NEW])
    assert '--cpunodebind=0 --membind=1' in open(os.path.join(w.aws, 'power')).read()
    w.end()


def test_machine_barrier_arguments():
    one_machine('BARRIER_ARGS=""; sed -i s/100000/20/ $LAB/fase3a/banco/barriera.c', ['ERRORE|barriera 1: uscita rifiutata', 'thread=4', 'PAGINE|codice=0'], ['\nFNX|BARRIERA|']).end()
    one_machine('BARRIER_ARGS="8 19"', ['ERRORE|barriera 1: uscita rifiutata'], ['\nFNX|BARRIERA|']).end()


def test_machine_barrier_time():
    """The second barrier never ends: the time is limited, the number of the first is still in the lines, the other steps go on."""
    one_machine("BARRIER_MIN=1; MIN_S=3; printf '#include <stdio.h>\\n#include <unistd.h>\\nint main(void) { puts(\"FIRST\"); sleep(100); }' > $LAB/fase3a/banco/barriera.c",
                ['ERRORE|barriera 1: uscita rifiutata, codice 124: FIRST', 'ERRORE|barriera 2: tempo finito', 'PAGINE|codice=0', 'FINTE|']).end()


def test_machine_aws_command():
    one_machine('PATH0=$D/none', ['AWSCLI|manca|', 'PAGINE|codice=0', 'FINTE|']).end()
    one_machine('mkdir $D/old; printf "#!/bin/bash\\n[ \\$1 = --version ] && echo aws-cli/1.9; case \\"\\$*\\" in *--checksum-sha256*) echo Unknown options: --checksum-sha256;; *) echo no credentials;; esac\\n" > $D/old/aws; chmod +x $D/old/aws; PATH0=$D/old:$PATH0',
                ['aws-cli/1.9|checksum-sha256=no|']).end()
    one_machine('mkdir $D/odd; printf "#!/bin/bash\\necho broken\\n" > $D/odd/aws; chmod +x $D/odd/aws; PATH0=$D/odd:$PATH0', ['checksum-sha256=non so: broken']).end()


def test_machine_pages_and_fakes():
    one_machine('', ['PAGINE|codice=1', 'ERRORE|pagine grandi: ERROR: node0: 3 huge pages', 'FINTE|prova delle pagine: codice=0'], no_pages='').end()
    one_machine('echo "#error broken" >> $LAB/f2-exchange-prep/host/peers.c', ['PAGINE|codice=0', 'ERRORE|FPGA finte non compilate', 'ERRORE|programmi host non compilati', 'M7|c2h']).end()


def network_real_sdk():
    """The two steps the other tests replace: aws-fpga downloaded from GitHub at its commit, and its tools compiled."""
    w = World()
    w.launch()
    text = w.machine(REAL_SDK='yes')
    assert 'FNX|sdk|aws-fpga c0671419|' in text and 'ERRORE' not in text and 'M7|c2h' in text, text
    assert os.path.exists(os.path.join(w.dir, 'machine', 'aws-fpga', 'sdk', 'userspace', 'lib', 'so', 'libfpga_mgmt.so')), 'not the one just downloaded'
    w.end()


def test_machine_late():
    """The run ends late: the machine keeps the order at the cap, and never makes it later."""
    w = one_machine('T0=$(($(date +%s) - 3600))')
    power = open(os.path.join(w.aws, 'power')).read()
    off = int(re.search(r'off=(\d+)', w.lines[-1])[1])
    assert power.count('shutdown') == 1 and 3300 < off - w.now() <= 3600, (power, w.lines[-1])
    w.end()


# ------------------------------------------------------------------ collect.sh: the alarm
def one_alarm(start, calls=1, says=(), **change):
    w = finished(**change)
    w.run('collect.sh', True, says)
    verdict(w, start, calls)
    w.nothing_left()
    w.run('collect.sh', True)                                                 # a verdict is never computed again
    assert w.file('verdict').startswith(start)
    return w


def test_alarm_works():
    w = one_alarm('RIUSCITA')
    assert w.state()['calls'].get('TerminateInstances', 0) == 0, 'we have terminated it too'
    w.end()


def test_alarm_dead_and_machine_off_by_itself():
    one_alarm('NON RIUSCITA: la macchina si è spenta da sola', alarm_mode='self_off').end()


def test_alarm_dead():
    one_alarm("NON RIUSCITA: l'allarme è scattato, azione: nessuna, macchina: running", alarm_mode='dead').end()


def test_alarm_fails():
    one_alarm("NON RIUSCITA: AWS dice che l'azione dell'allarme è fallita", alarm_mode='fails').end()


def test_alarm_lies():
    one_alarm("NON RIUSCITA: AWS dice che l'azione è riuscita, ma la macchina è running", alarm_mode='lies').end()


def test_alarm_odd_reason():
    one_alarm('DA LEGGERE', alarm_mode='odd').end()


def test_alarm_by_hand():
    one_alarm('DA LEGGERE', alarm_mode='manual').end()


def test_alarm_ignored():
    one_alarm('NON FATTA: AWS non ha fatto scattare', alarm_mode='ignored').end()


def test_alarm_slow_machine():
    """The machine shuts down for 12 minutes: no verdict until it has ended, then the right one."""
    for mode, start in (('works', 'RIUSCITA'), ('self_off', 'NON RIUSCITA: la macchina si è spenta da sola')):
        w = finished(off_minutes=12, alarm_mode=mode)
        w.run('collect.sh', False, 'la macchina si sta ancora spegnendo')
        assert not w.file('verdict') and w.state()['alarms'], w.out
        w.wait(5)
        w.run('collect.sh', True)
        verdict(w, start)
        w.nothing_left()
        w.end()


def test_alarm_other_text():
    one_alarm('RIUSCITA', action_text='arn:aws:swf:us-east-1:111122223333:action/actions/AWS_EC2.InstanceId.Terminate/1.0').end()
    one_alarm('DA LEGGERE', action_text='arn:aws:swf:us-east-1:111122223333:action/actions/AWS_EC2.InstanceId.Stop/1.0').end()


def test_alarm_missing():
    """launch.sh stopped before the alarm: collect.sh makes it, at the second try, and fires it."""
    w = finished(alarms={})
    w.run('collect.sh', True, ["manca l'allarme: lo faccio adesso", 'AWS non lo ha fatto: riprovo'], FAKE_FAIL=f'PutMetricAlarm:{w.state()["calls"]["PutMetricAlarm"] + 1}:InternalError')
    verdict(w, 'RIUSCITA')
    w.nothing_left()
    w.end()


def test_alarm_no_action_written():
    one_alarm('DA LEGGERE: macchina terminata (Client.UserInitiatedShutdown), ma nella storia non c\'è nessuna azione', alarm_mode='silent').end()


def test_alarm_no_measures():
    one_alarm('NON FATTA: AWS non ha ancora nessuna misura', 0, points=0).end()


def test_alarm_not_ready():
    for patch, why in (({'StateValue': 'INSUFFICIENT_DATA'}, 'non è ancora in stato OK'), ({'ActionsEnabled': False}, 'ActionsEnabled=False'), ({'Threshold': 90.0}, 'Threshold=90.0'), ({'AlarmActions': ['arn:aws:automate:us-east-1:ec2:stop']}, 'AlarmActions=['),
                       ({'Dimensions': [{'Name': 'InstanceId', 'Value': 'i-0'}]}, 'Dimensions='), ({'StateValue': 'ALARM'}, 'già scattato')):
        w = World()
        w.state(alarm_patch=patch)
        w.launch()
        w.quick()
        w.wait(10)
        w.run('collect.sh', True)
        verdict(w, 'NON FATTA', 0)
        assert why in w.file('verdict'), w.file('verdict')
        w.nothing_left() if patch.get('Dimensions') is None else None
        w.end()


def test_alarm_fired_before():
    w = finished()
    a = next(iter(w.state()['alarms']))
    w.state(history=[{'AlarmName': a, 'Timestamp': '2026-12-25T10:00:00+00:00', 'HistoryItemType': 'Action', 'HistorySummary': 'x',
                      'HistoryData': json.dumps({'actionState': 'Succeeded', 'notificationResource': 'arn:aws:automate:us-east-1:ec2:terminate'})}])
    w.run('collect.sh', True, 'STORIA 2026-12-25T10:00:00')
    verdict(w, "NON FATTA: l'allarme è già scattato prima", 0)
    assert 'MACCHINA' not in w.out
    w.nothing_left()
    w.end()


def test_alarm_too_late():
    w = finished()
    w.wait(65)
    w.run('collect.sh', True)
    verdict(w, 'NON FATTA: la macchina si spegne da sola', 0)
    w.nothing_left()
    w.end()


def test_alarm_not_read():
    """AWS never answers about the machine, or about the history: no verdict, nothing terminated; then it answers."""
    for op in ('DescribeAlarmHistory', 'DescribeInstances'):
        w = finished()
        n = w.state()['calls'].get(op, 0)
        fail = ','.join(f'{op}:{k}:InternalError' for k in range(n + (2 if op == 'DescribeAlarmHistory' else 3), n + 60))
        w.run('collect.sh', False, "non si sa ancora com'è andata", FAKE_FAIL=fail)
        assert not w.file('verdict') and 'TerminateInstances' not in w.state()['log'], w.out
        if op == 'DescribeAlarmHistory':                                      # and again
            w.run('collect.sh', False, FAKE_FAIL=op + ':*:InternalError')
            assert not w.file('verdict') and w.file('fired'), w.out
        w.run('collect.sh', True)
        verdict(w, 'RIUSCITA')
        w.nothing_left()
        w.end()


def test_page_closed_and_late():
    """The page closes at the firing, and they come back when AWS has forgotten the machine: it must end, with the results."""
    w = finished()
    w.run('collect.sh', None, FAKE_KILL='SetAlarmState')
    assert w.state()['log'][-1] == 'SetAlarmState' and w.file('fired') and not w.file('verdict')
    w.wait(75)
    w.run('collect.sh', False, FAKE_FAIL='DescribeAlarmHistory:*:InternalError')       # nor does it give the history: not yet
    assert not w.file('verdict')
    w.run('collect.sh', True, ['RISULTATI: completi', 'STORIA'])
    verdict(w, 'DA LEGGERE: AWS ha già dimenticato la macchina')
    w.nothing_left()
    w.end()


def test_page_closed_before_firing():
    """The note is written, the alarm not fired; they come back when the machine has gone off by itself: the alarm has not failed."""
    w = finished()
    i = next(iter(w.state()['machines']))
    open(os.path.join(w.home, 'fnx-short-' + i, 'fired'), 'w').write(f'fnx-trial-x {int(w.now())}\n')
    m = w.state()['machines'][i]
    m.update(state='terminated', reason='Client.InstanceInitiatedShutdown', ends=w.now() + 5400)
    w.state(machines={i: m}, volumes={})
    w.wait(100)
    w.run('collect.sh', True, 'RISULTATI: completi')
    verdict(w, 'NON FATTA: lo scatto non compare', 0)
    w.nothing_left()
    w.end()


def test_page_closed():
    """Closed between the note and the firing: the trial is made. Closed after our own termination: the verdict does not change."""
    w = finished()
    i = next(iter(w.state()['machines']))
    open(os.path.join(w.home, 'fnx-short-' + i, 'fired'), 'w').write(f'fnx-trial-x {int(w.now())}\n')
    w.wait(1)
    w.run('collect.sh', True, 'non era mai partita: la rifaccio')
    verdict(w, 'RIUSCITA')
    w.end()
    w = finished(alarm_mode='lies')
    w.run('collect.sh', None, FAKE_FAIL='DeleteAlarms:1:InternalError')
    os.remove(glob.glob(w.home + '/fnx-short-i-*/closed')[0])
    w.run('collect.sh', True)
    verdict(w, 'NON RIUSCITA')
    w.nothing_left()
    w.end()


# ------------------------------------------------------------------ collect.sh: the rest
def test_collect_running():
    w = World()
    w.launch()
    w.run('collect.sh', True, ['NON ANCORA FINITA', 'Il comando da rilanciare'])
    assert 'TerminateInstances' not in w.state()['log'] and not w.file('verdict')
    w.state(alarms={})
    w.run('collect.sh', True, "mancava l'allarme: lo rifaccio")
    assert w.state()['alarms']
    w.wait(120)                                                               # past the cap
    w.run('collect.sh', True, "NON FATTA: macchina accesa oltre il tetto")
    w.nothing_left()
    w.end()


def test_collect_never_started():
    w = World()
    w.launch()
    open(os.path.join(w.aws, 'console'), 'w').write('boot\n')
    w.run('collect.sh', True, 'NON ANCORA FINITA')
    w.wait(11)
    w.run('collect.sh', None, 'NON ANCORA FINITA', FAKE_FAIL='GetConsoleOutput:*:InternalError')          # no answer is not "never started"
    assert 'TerminateInstances' not in w.state()['log']
    w.run('collect.sh', True, 'NON FATTA: la corsa non è mai partita')
    w.nothing_left()
    w.end()


def test_collect_lost_lines():
    w = finished(truncate=5)
    w.run('collect.sh', False, ['la corsa è finita ma sono arrivate', 'FNX_COMUNQUE=si'])
    assert 'TerminateInstances' not in w.state()['log'] and 'SetAlarmState' not in w.state()['log']
    b = World(w)
    b.state(truncate=0)                                                       # they arrive later
    b.run('collect.sh', True)
    verdict(b, 'RIUSCITA')
    b.end()
    w.run('collect.sh', True, 'RISULTATI: INCOMPLETI', FNX_COMUNQUE='si')
    verdict(w, 'NON FATTA: risultati incompleti', 0)
    w.nothing_left()
    w.end()


def test_two_pages():
    """The same command in two pages: the second stops before it does anything."""
    w = finished()
    for name in ('collect.sh', 'launch.sh'):
        n = len(w.state()['log'])
        with open(f'{w.home}/.fnx-short-{name}.lock', 'w') as f:
            fcntl.flock(f, fcntl.LOCK_EX)
            w.run(name, False, 'sta già girando in un\'altra pagina', FNX_SPENDO='si')
        assert len(w.state()['log']) == n, 'it talked to AWS'
    first = subprocess.Popen(['bash', os.path.join(KIT, 'aws', 'collect.sh')], env=w.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    while not w.file('fired'):
        time.sleep(0.02)
    assert first.poll() is None
    w.run('collect.sh', False, 'sta già girando in un\'altra pagina')
    first.wait(100)
    assert w.file('verdict').startswith('RIUSCITA')
    w.nothing_left()
    w.end()


def test_other_region():
    w = World()
    for name in ('launch.sh', 'collect.sh'):
        w.run(name, False, 'questa CloudShell è in eu-south-1', AWS_REGION='eu-south-1', FNX_SPENDO='si')
    assert not w.state().get('log')
    w.end()


def test_collect_no_answer():
    """AWS does not answer about a machine we have already seen: that is not a machine that is gone."""
    w = World()
    w.launch()
    w.run('collect.sh', True, 'NON ANCORA FINITA')
    w.quick()
    n = w.state()['calls']['DescribeInstances']
    w.run('collect.sh', False, 'AWS non ha risposto', FAKE_FAIL=f'DescribeInstances:{n + 2}:InternalError')
    assert not w.file('verdict') and w.state()['alarms'], w.out
    w.run('collect.sh', True)
    verdict(w, 'RIUSCITA')
    w.end()


def test_collect_disk_left():
    w = finished()
    w.state(volumes={**w.state()['volumes'], 'vol-x': {'tags': {'fnx-prova': 'f2-short-run'}, 'machine': 'x'}})
    w.run('collect.sh', False, '1 dischi nostri ci sono ancora')
    assert 'Non resta niente' not in w.out
    w.end()


def test_collect_after_the_end():
    w = finished()
    s = w.state()
    for m in s['machines'].values():
        m.update(state='terminated', reason='Client.InstanceInitiatedShutdown')
    w.state(machines=s['machines'], volumes={})
    w.run('collect.sh', True, 'RISULTATI: completi')
    verdict(w, 'NON FATTA: la macchina non è più accesa', 0)
    w.nothing_left()
    w.end()


def test_collect_unknown_machine():
    w = finished(forgotten=1)
    s = w.state()['machines']
    w.state(machines={})
    w.run('collect.sh', False, 'AWS non la vede. Se')
    assert not w.file('closed') and w.state()['alarms'], w.out
    w.state(machines=s, forgotten=0)
    w.run('collect.sh', True)
    verdict(w, 'RIUSCITA')
    w.end()


def test_collect_stubborn_machine():
    w = finished(alarm_mode='dead', immortal=1)
    w.run('collect.sh', False, 'TERMINAZIONE NON CONFERMATA')
    assert w.state()['alarms'] and not w.file('closed')
    w.state(immortal=0)
    w.run('collect.sh', True)
    verdict(w, 'NON RIUSCITA')
    w.nothing_left()
    w.end()


def test_collect_other_cloudshell():
    """The home of CloudShell is empty: the machine is found by its tag."""
    w = finished()
    shutil.rmtree(glob.glob(w.home + '/fnx-short-i-*')[0])
    w.run('collect.sh', True)
    verdict(w, 'RIUSCITA')
    w.nothing_left()
    w.end()


# ------------------------------------------------------------------ files, times, costs, numbers
def test_static():
    for s in glob.glob(KIT + '/aws/*.sh') + glob.glob(HERE + '/*.sh'):
        subprocess.run(['bash', '-n', s], check=True)
    old = 'fb19a1f2'                                                          # the commit of December 21
    d = subprocess.run(['git', '-C', ROOT, 'diff', '--stat', old, '--', 'lab/rtl-fpga/fase3a/misura'], capture_output=True, text=True, check=True).stdout
    assert not d, f'the measuring program is not that of December 21: {d}'
    t = {k: int(v) for k, v in re.findall(r'^([A-Z_]+)=(\d+)$', open(KIT + '/aws/limits.sh').read(), re.M)}
    load, m = t['IMAGE_MIN'], t['MEASURE_MIN']
    worst = 5 + t['FETCH_MIN'] + t['GIT_MIN'] + t['SDK_MIN'] + t['GCC_MIN'] + 2 * (load + m) + m + load + t['XDMA_MIN'] + m + load + m + t['BARRIER_MIN'] + 2 * t['AWSCLI_MIN'] + t['PAGES_MIN'] + t['FAKES_MIN'] + t['GCC_MIN'] + 5
    assert worst < t['CAP_MIN'], f'{worst} min of steps, cap {t["CAP_MIN"]}'
    assert t['ALARM_READY_MIN'] + t['JUDGE_MIN'] < t['TEST_NEEDS_MIN'] < t['HOLD_MIN'] < t['CAP_MIN']
    a = subprocess.run([sys.executable, KIT + '/aws/cost.py'], capture_output=True, text=True).stdout
    b = subprocess.run(['awk', '-F=', '-f', KIT + '/aws/cost.awk', KIT + '/aws/limits.sh'], capture_output=True, text=True).stdout
    assert a == b and '2.27' in a and '5.10' in a, (a, b)
    return f'steps at their maximum {worst} min of {t["CAP_MIN"]}'


def test_user_data_size():
    w = World()
    w.launch()
    n = os.path.getsize(os.path.join(w.aws, 'user-data.sh'))
    assert n < 16000, n
    w.end()
    return f'{n} bytes of 16384'


def test_compare():
    day = open(os.path.join(LAB, 'fase3a', 'risultati', 'corsa-21-12.txt')).read()
    good = day + ''.join(f'FNX|BARRIERA|tipo=attiva|thread=8|barriere=100000|ns_per_barriera={n}\n' for n in (900, 1500, 1200))
    cases = {
        'same': (good, 0, ['SI RIPETONO. Dentro 37', 'da 2.74 a 6.38', 'mediana 1.20', '6.64 (caso leggero) e 5.34 us (pesante): basta']),
        'twice': (good.replace('bar4_scrivi4K_rileggi|n=200|min=3229|p50=3260', 'bar4_scrivi4K_rileggi|n=200|min=3229|p50=7000'), 1, ['DIVERSI. Dentro 36, fuori 1', 'M6 bar4_scrivi4K_rileggi']),
        'no M7': (re.sub(r'FNX\|M7.*\n', '', good), 1, ['INCOMPLETO: 29 su 37']),
        'errors': (good.replace('FNX|FINE_MISURA|errori=0', 'FNX|FINE_MISURA|errori=1', 1), 1, ['INCOMPLETO: 33 su 37', "strada con l'host: NON CALCOLATA"]),
        'other image': (re.sub(r'(INIZIO_MISURA.*)base=0x0(.*\n(?:FNX\|M[1-5].*\n)+)', r'\1base=0x1100\2', good), 1, ['INCOMPLETO: 12 su 37', 'SCAMBIO CON 8 FPGA: NON CALCOLATO']),
        'no M3': (re.sub(r'FNX\|M3.*\n', '', good), 1, ['INCOMPLETO: 29 su 37', 'NON CALCOLATO. MANCA: M3']),
        'slow barrier': (re.sub(r'(tipo=attiva.*barriera=)\d+', r'\g<1>6000', good), 0, ['pesante): basta solo nel caso leggero', '4.42 us (pesante): NON basta']),
        'four threads': (good.replace('attiva|thread=8', 'attiva|thread=4'), 0, ['BARRIERA VELOCE, 8 thread: NON MISURATA']),
        'slow link': (re.sub(r'(M[12]\|beat=1\|.*p50=)(\d+)', lambda m: m[1] + str(int(m[2]) * 3), good), 1, ['NON CI STA'])}
    cases['the speed of today'] = good, 0, ['per 5,5 volte Verilator a 19.96 kHz, un ciclo deve durare 9.11 us', 'per lo scambio non resta tempo']
    for name, (text, rc, wants) in cases.items():
        with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
            f.write(text)
            f.flush()
            r = subprocess.run([sys.executable, KIT + '/compare.py', f.name, *([] if 'today' in name else ['9.27'])], capture_output=True, text=True)
            second = subprocess.run(['awk', '-f', KIT + '/compare.awk', LAB + '/fase3a/risultati/barriera-sviluppo-21-12.txt', LAB + '/fase3a/risultati/corsa-21-12.txt', f.name], capture_output=True, text=True).stdout
            otto = subprocess.run(['awk', '-v', 'matrice=' + LAB + '/lr10-fnxir/risultati/compila-10x10-senza-morti-k320.txt', '-f', LAB + '/fase3a/conto/otto.awk', LAB + '/fase3a/risultati/taratura.txt', f.name], capture_output=True, text=True).stdout
        for s in wants:
            assert s in r.stdout, f'{name}: "{s}" missing in\n{r.stdout}{r.stderr}'
        assert r.returncode == rc, f'{name}: exit code {r.returncode}'
        first = [x for x in r.stdout.splitlines() if '|' in x] + [re.match(r'ESITO.*mancanti \d+', r.stdout[r.stdout.index('ESITO'):])[0]]
        assert first == second.splitlines(), f'{name}: the two ways differ\n' + '\n'.join(x for x in second.splitlines() if x not in first)
        t = re.search(r'strada diretta da ([\d.]+) a ([\d.]+)', r.stdout)
        assert not t or f'{t[1]}' in otto and t[2] in otto, f'{name}: otto.awk says\n{otto}'
    e = subprocess.run([sys.executable, KIT + '/compare.py', '--expected'], capture_output=True, text=True).stdout
    assert e == open(KIT + '/expected.txt').read(), 'expected.txt is not what compare.py writes'


# ------------------------------------------------------------------ a page that closes, or an error of AWS, at each call of collect.sh
def interrupted(case):
    mode, how, k = case
    w = finished(alarm_mode=mode)
    base = len(w.state()['log'])
    env = {'FAKE_KILL': str(base + k)} if how == 'kill' else {'FAKE_FAIL': f'*:{base + k}:InternalError' + (':after' if how == 'after' else '')}
    try:
        w.run('collect.sh', None, **env)
        touched = len(w.state()['log']) >= base + k
        for _ in range(4):
            if w.file('closed') is not None and glob.glob(w.home + '/fnx-short-i-*/closed') and not w.state()['alarms']:
                break
            w.wait(2)
            w.run('collect.sh', None)
        v = w.file('verdict')
        w.nothing_left()
        if mode == 'works':
            assert v.startswith('RIUSCITA'), f'a good alarm, and the verdict is "{v}"\n{w.out}'
        else:
            assert v.startswith('NON RIUSCITA'), f'a bad alarm ({mode}), and the verdict is "{v}"\n{w.out}'
        assert w.state()['firings'] == 1, f'fired {w.state()["firings"]} times'
        return touched, ''
    except AssertionError as e:
        return True, f'{case}: {e}'
    finally:
        w.end()


def launch_interrupted(k):
    """The page closes at the k-th call of launch.sh. If a machine is on, collect.sh finds it, tries its alarm, leaves nothing."""
    w = World()
    try:
        w.launch(None, (), FAKE_KILL=str(k))
        touched = len(w.state()['log']) >= k
        if w.state()['machines']:
            w.quick()
            w.wait(10)
        for _ in range(3):
            w.run('collect.sh', None)
            w.wait(2)
        w.nothing_left()
        assert not w.state()['serial'] or w.file('verdict').startswith('RIUSCITA'), f'verdict: {w.file("verdict")}\n{w.out}'
        return touched, ''
    except AssertionError as e:
        return True, f'launch.sh, {k}: {e}'
    finally:
        w.end()


def sweep(pool):
    bad, n = [], 0
    jobs = {}
    for mode in ('works', 'lies', 'self_off'):
        w = finished(alarm_mode=mode)
        base = len(w.state()['log'])
        w.run('collect.sh', True)
        calls = len(w.state()['log']) - base
        w.end()
        for how in ('kill', 'fail', 'after') if mode == 'works' else ('kill',):
            for k in range(1, calls + 1):
                jobs[pool.submit(interrupted, (mode, how, k))] = 1
    w = World()
    w.launch()
    for k in range(1, len(w.state()['log']) + 1):
        jobs[pool.submit(launch_interrupted, k)] = 1
    w.end()
    for j in concurrent.futures.as_completed(jobs):
        touched, text = j.result()
        n += 1
        if text:
            bad.append(re.sub(r'(FNX\|M.*\n)+', '', text))
        elif not touched:
            bad.append('a call that was not reached')
    return n, bad


def main():
    a = argparse.ArgumentParser()
    a.add_argument('names', nargs='*')
    a.add_argument('--sweep', action='store_true')
    a.add_argument('--network', action='store_true')
    a.add_argument('--save', action='store_true')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    tests = [(k[5:], f) for k, f in globals().items() if k.startswith('test_') and (not a.names or any(k[5:].startswith(n) for n in a.names))]
    tests += [('network_real_sdk', network_real_sdk)] if a.network else []
    t0, lines, failed = time.time(), [], 0
    server = subprocess.Popen([os.path.join(HERE, 'bin', 'aws'), '--serve', SERVER], env={**os.environ, 'FNX_AWSCLI': AWSCLI})
    atexit.register(lambda: (server.kill(), shutil.rmtree(os.path.dirname(SERVER), ignore_errors=True)))
    while not os.path.exists(SERVER):
        time.sleep(0.05)

    def one(f):
        t = time.time()
        try:
            return True, f() or '', time.time() - t
        except Exception as e:                                                  # a test that breaks has failed
            return False, f'{type(e).__name__}: {e}'[-3000:], time.time() - t
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for (name, _f), (ok, note, s) in zip(tests, pool.map(one, [f for _n, f in tests])):
            failed += not ok
            lines.append(f'{"ok  " if ok else "FAIL"}  {name}' + (f': {note}' if note else ''))
            print(lines[-1] + f'  [{s:.0f} s]', flush=True)
        if a.sweep:
            n, bad = sweep(pool)
            failed += len(bad)
            lines.append(f'{"FAIL" if bad else "ok  "}  sweep: collect.sh stopped, or answered with an error, at each call, and launch.sh stopped at each call: {n} cases, {len(bad)} wrong')
            lines += bad[:5]
            print('\n'.join(lines[-1 - len(bad[:5]):]), flush=True)
    lines.append(f'{len(tests)} tests' + (' and the sweep' if a.sweep else '') + f': {"FAILED " + str(failed) if failed else "all passed"}')
    print(lines[-1], f'in {time.time() - t0:.0f} s')
    if a.save and not a.names:
        os.makedirs(KIT + '/results', exist_ok=True)
        open(KIT + '/results/tests.txt', 'w').write('\n'.join(lines) + '\n')
    return failed != 0


if __name__ == '__main__':
    raise SystemExit(main())
