"""launch.sh and collect.sh with a fake `aws` (no real call, no cost): every situation, and what must hold in each.

The fake keeps the machine, the alarm and the console as files, so that "nothing was started" and "nothing is left on" are read from the
fake account, not from the messages. Usage: python3 test_fake_aws.py
"""
import datetime
import hashlib
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..', '..'))
SHA = '0123456789abcdef0123456789abcdef01234567'
COLLECT = f'export FNX_SHA={SHA}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/{SHA}/lab/rtl-fpga/verilator-lr10/aws/collect.sh | bash'
LIMITS = dict(re.findall(r'^(\w+)=(.+)$', open(f'{HERE}/limits.sh').read(), re.M))
CEILING, START, EARLY, LAST = (int(LIMITS[x]) for x in ('CEILING_MIN', 'START_MIN', 'EARLY_MIN', 'LAST_MIN'))

# files in $FAKE: state, launch, console, alarm, other (another machine of the project); "faults" is a list of words
FAKE = r'''#!/bin/bash
echo "$*" >> $FAKE/calls
[ "${AWS_REGION:-}" = us-east-1 ] || { echo "wrong region" >&2; exit 1; }
has() { case " $(cat $FAKE/faults) " in *" $1 "*) true;; *) false;; esac; }
err() { echo "An error occurred ($1)" >&2; exit 254; }
has warning && echo "a warning of the CLI" >&2
has all-fail && exit 255
state=$(cat $FAKE/state)
case "$*" in
  *get-caller-identity*) echo 123456789012;;
  *describe-images*) has wrong-image && printf '1\tOther\t/dev/sda1\n' || printf '099720109477\tubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-20261218\t/dev/sda1\n';;
  *describe-vpcs*) has no-vpc && echo None || echo vpc-1;;
  *describe-instance-type-offerings*) has no-zones && echo None || printf 'us-east-1a\tus-east-1b\n';;
  *describe-subnets*) case "$*" in *us-east-1a*) echo subnet-a;; *) echo subnet-b;; esac;;
  *"iam get-role"*) has no-role && exit 254; echo role;;
  *create-service-linked-role*) has role-refused && err AccessDenied; has role-taken && err "InvalidInput): has been taken (x"; echo made;;
  *put-metric-alarm*) has alarm-refused && err AccessDenied; touch $FAKE/alarm;;
  *describe-alarms*) [ -f $FAKE/alarm ] && echo 1 || echo 0;;
  *delete-alarms*) has alarm-stays && err Throttling; rm -f $FAKE/alarm;;
  *run-instances*--dry-run*) has not-allowed && err UnauthorizedOperation; err DryRunOperation;;
  *run-instances*) [ "${AWS_MAX_ATTEMPTS:-}" = 1 ] || { echo "the CLI may try again by itself" >&2; exit 1; }
     for x in $(cat $FAKE/faults); do case $x in refused-*) err "${x#refused-}";; esac; done; has quota && err VcpuLimitExceeded; has full && err InsufficientInstanceCapacity
     case "$*" in *subnet-a*) has a-full && err InsufficientInstanceCapacity;; esac
     has no-permission && err UnauthorizedOperation; echo running > $FAKE/state; for x in InternalError Unavailable ServiceUnavailable 500 502 503 504 RequestLimitExceeded NeverSeen; do has code-$x && err "$x"; done; has lost && { echo "Read timeout on endpoint URL" >&2; exit 255; }; has page-closed && { P=$(ps -o ppid= -p $PPID | tr -d " "); grep -qa launch.sh /proc/$P/cmdline && kill -KILL $P; kill -KILL $PPID; exit 1; }; has bad-name && { echo '???'; exit 0; }; echo i-0new;;
  *terminate-instances*) has terminate-fails && err RequestLimitExceeded; echo terminated > $FAKE/state; echo shutting-down;;
  *"wait instance-terminated"*) exit 0;;
  *get-console-output*--latest*) has no-latest && exit 255; [ $state = terminated ] && exit 255; cat $FAKE/console;;
  *get-console-output*) [ -f $FAKE/console-old ] && cat $FAKE/console-old || { [ $state = forgotten ] && exit 254; cat $FAKE/console; };;
  *describe-instances*Name=tag-key*) [ -s $FAKE/other ] && cat $FAKE/other; [ $state = running ] && printf 'i-0new\tverilator-lr10\n'; exit 0;;
  *describe-instances*--instance-ids*State.Name*) has state-fails && exit 255; [ $state = forgotten ] && err InvalidInstanceID.NotFound; echo $state;;
  *describe-instances*--instance-ids*LaunchTime*) has no-launch-time && exit 255; [ $state = forgotten ] && exit 254; cat $FAKE/launch;;
  *describe-instances*LaunchTime,InstanceId*) has list-fails && exit 255; case $state in none|forgotten) ;; *) printf '%s\ti-0new\t%s\n' "$(cat $FAKE/launch)" $state;; esac;;
  *describe-instances*length*) case $state in running|stopped|shutting-down) echo 1;; *) echo 0;; esac;;
  *describe-volumes*) echo 0;;
  *) echo "fake aws: unexpected $*" >&2; exit 1;;
esac
'''
STARTED = f'[ 1.0] boot\nFNX|START|2026-12-26T10:00:00Z|c7i.16xlarge|commit={SHA[:12]}\nFNX|files|6 at the commit|0min\n'
DONE = STARTED + 'FNX|NUMBER|11.2 kHz|guide|28|pinned\nFNX|END|170min|number|lines=4|errors=0|allcores_errors=0\n'
SILENT = '[ 1.0] boot\n'


class Account:
    def __init__(self, state='none', console=STARTED, faults='', minutes=30, other='', alarm=False, old=None):
        self.dir = tempfile.TemporaryDirectory()
        d = self.dir.name
        os.makedirs(f'{d}/bin')
        os.makedirs(f'{d}/home')
        launch = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(minutes=minutes, seconds=5)
        for name, text in (('bin/aws', FAKE), ('bin/sleep', '#!/bin/sh\n'), ('state', state), ('console', console), ('faults', faults), ('other', other),
                           ('calls', ''), ('launch', launch.replace(microsecond=0).isoformat())):
            with open(f'{d}/{name}', 'w') as f:
                f.write(text)
        for name in ('aws', 'sleep'):
            os.chmod(f'{d}/bin/{name}', 0o755)
        if alarm:
            open(f'{d}/alarm', 'w').close()
        if old is not None:
            self.set('console-old', old)

    def set(self, name, text):
        with open(f'{self.dir.name}/{name}', 'w') as f:
            f.write(text)

    def read(self, name):
        with open(f'{self.dir.name}/{name}') as f:
            return f.read()

    def run(self, script, machine='c7i.16xlarge', **more):
        d = self.dir.name
        env = {'PATH': f'{d}/bin:{os.environ["PATH"]}', 'HOME': f'{d}/home', 'FAKE': d, 'AWS_REGION': 'eu-south-1', 'FNX_SHA': SHA, 'FNX_LOCALE': ROOT, **more}
        if machine:
            env['FNX_TIPO'] = machine
        r = subprocess.run(['bash', f'{HERE}/{script}'], env=env, capture_output=True, text=True, timeout=300)
        self.code, self.out, self.err = r.returncode, r.stdout, r.stderr
        return self

    on = property(lambda self: self.read('state').strip() == 'running')
    alarm = property(lambda self: os.path.exists(f'{self.dir.name}/alarm'))
    asked = property(lambda self: [x for x in self.read('calls').splitlines() if 'run-instances' in x and '--dry-run' not in x])


def expect(a, ok, *texts):
    missing = [t for t in texts if t not in a.out + a.err]
    assert ok and not missing, f'missing {missing}\ncode {a.code}, on {a.on}, alarm {a.alarm}\n{a.out}\n{a.err}\n{a.read("calls")}'


def launch_cases():
    for m in LIMITS['TYPES'].split(','):
        a = Account().run('launch.sh', m)
        expect(a, a.code == 0 and a.on and a.alarm and len(a.asked) == 1, 'CORSA PARTITA', COLLECT, 'Ora limite')
        c = a.asked[0]
        assert f'--instance-type {m} --count 1' in c and '--instance-initiated-shutdown-behavior terminate' in c and '"DeleteOnTermination":true' in c, c
        assert '"VolumeSize":100' in c and c.count('Key=fnx-prova,Value=verilator-lr10') == 2, c
        assert f'--evaluation-periods {CEILING // 5} --datapoints-to-alarm {CEILING // 5} --threshold 0' in a.read('calls') and 'ec2:terminate' in a.read('calls')
        yield
    # nothing may be started
    for faults, other, machine, text in (
            ('', '', 'c7i.metal-48xl', 'non ammessa'), ('', '', 'c7i.16xlarge,c8a.16xlarge', 'non ammessa'), ('', '', '16xlarge', 'non ammessa'), ('', '', None, 'manca FNX_TIPO'),
            ('', 'i-0syn\tcore-v4-sintesi\n', 'c8a.16xlarge', 'Si rilancia quando quella ha finito'), ('wrong-image', '', 'c8a.16xlarge', 'immagine inattesa'),
            ('no-vpc', '', 'c8a.16xlarge', 'nessuna VPC'), ('no-zones', '', 'c8a.16xlarge', 'nessuna zona di us-east-1 offre'), ('no-role role-refused', '', 'c8a.16xlarge', 'non accendo'),
            ('not-allowed', '', 'c8a.16xlarge', 'prova a secco'), ('all-fail', '', 'c8a.16xlarge', '')):
        a = Account(faults=faults, other=other).run('launch.sh', machine)
        expect(a, a.code != 0 and not a.on and not a.asked, text)
        yield
    a = Account(state='running').run('launch.sh')
    expect(a, a.code == 1 and not a.asked, 'prima si raccoglie', COLLECT)
    for faults, text in (('quota', 'quota insufficiente'), ('full', 'nessuna zona ha posto')):
        a = Account(faults=faults).run('launch.sh')
        expect(a, a.code == 1 and not a.on and not a.alarm, text)
    a = Account(faults='a-full').run('launch.sh')
    expect(a, a.code == 0 and a.on, 'us-east-1a: nessun posto', 'us-east-1b: accesa')
    for faults in ('no-role', 'no-role role-taken', 'warning', 'no-launch-time'):
        a = Account(faults=faults).run('launch.sh')
        expect(a, a.code == 0 and a.on and a.alarm, 'CORSA PARTITA')
        yield
    # started, then something is wrong: the machine goes, or the person is told how to switch it off
    a = Account(faults='alarm-refused').run('launch.sh')
    expect(a, a.code == 1 and not a.on, 'allarme non creato')
    a = Account(faults='alarm-refused terminate-fails').run('launch.sh')
    expect(a, a.code == 1, 'terminazione NON riuscita', COLLECT)
    a = Account(faults='bad-name').run('launch.sh')
    expect(a, a.code == 1, 'cercala in EC2', COLLECT)
    a = Account(console=SILENT).run('launch.sh')
    expect(a, a.code == 1 and not a.on and not a.alarm, 'non è partita', 'terminata')
    a = Account(console=SILENT, faults='terminate-fails').run('launch.sh')
    expect(a, a.code == 1 and a.on and a.alarm, 'terminazione NON riuscita', COLLECT)
    a = Account(console=STARTED + 'FNX|END|0min|files|lines=3|errors=1\n').run('launch.sh')
    expect(a, a.code == 1 and a.on and a.alarm, 'si è fermata subito', COLLECT)
    yield
    # one measurement only: after one has been started from this folder nothing starts, whatever has become of it, and AWS is not even called
    old = 'a' * 40
    for state in ('none', 'running', 'terminated', 'forgotten'):
        for folder, by, text in (('fnx-vl-20261224-150000', f'#!/bin/bash\nexport CEILING_MIN=330 FNX_SHA={old} FNX_T0=$(date +%s)\n', COLLECT.replace(SHA, old)),
                                 ('fnx-vl-collect-i-0old', None, COLLECT)):
            a = Account(state=state)
            os.makedirs(f'{a.dir.name}/home/{folder}')
            a.set(f'home/{folder}/machine.txt', 'i-0old\n')
            if by:
                a.set(f'home/{folder}/user-data.sh', by)
            before = sorted(os.listdir(f'{a.dir.name}/home'))
            a.run('launch.sh', 'c8a.16xlarge')
            expect(a, a.code == 1 and a.read('calls') == '' and a.read('state') == state, "FERMO: una misura c'è già stata", 'i-0old', text, 'nella chat')
            assert 'FNX_ANCORA' not in a.out + a.err and sorted(os.listdir(f'{a.dir.name}/home')) == before, a.out
        yield
    a = Account(state='terminated')
    os.makedirs(f'{a.dir.name}/home/fnx-vl-1')
    a.set('home/fnx-vl-1/machine.txt', 'i-0old\n')
    for word, starts in (('no', False), ('1', False), ('si', True)):
        a.run('launch.sh', FNX_ANCORA=word)
        expect(a, a.on == starts and len(a.asked) == starts, 'CORSA PARTITA' if starts else 'FERMO')
    # a machine started whose name was not read, and gone by itself: it was a measurement all the same
    a = Account(faults='bad-name').run('launch.sh')
    a.set('state', 'terminated')
    a.set('faults', '')
    a.run('launch.sh')
    expect(a, a.code == 1 and len(a.asked) == 1, 'FERMO', 'nome non letto')
    a.run('collect.sh', None)
    expect(a, a.code == 0, 'già terminata')
    # the start was asked and the answer never came (or the page was closed right then): the machine may be there
    codes = [f'code-{x}' for x in ('InternalError', 'Unavailable', 'ServiceUnavailable', '500', '502', '503', '504', 'RequestLimitExceeded', 'NeverSeen')]
    for faults, text in [(x, 'Una macchina può essere accesa') for x in ['lost'] + codes] + [('page-closed', '')]:
        a = Account(faults=faults).run('launch.sh')
        expect(a, a.code == (-9 if faults == 'page-closed' else 1) and len(a.asked) == 1 and a.on, text)
        assert faults == 'page-closed' or COLLECT in a.out, a.out
        a.set('state', 'terminated')
        a.set('faults', '')
        a.run('launch.sh')
        expect(a, a.code == 1 and len(a.asked) == 1, 'FERMO', 'nome non letto')
    yield
    # a clear refusal leaves nothing behind, and a good start leaves only the name of the machine
    for faults in ['quota', 'full', 'no-permission', ''] + ['refused-' + x for x in ('Unsupported', 'InstanceLimitExceeded', 'PendingVerification', 'OptInRequired', 'InvalidParameterValue', 'InvalidSubnetID.NotFound', 'InvalidAMIID.NotFound')]:
        a = Account(faults=faults).run('launch.sh')
        left = [x for x in os.listdir(f'{a.dir.name}/home/{os.listdir(a.dir.name + "/home")[0]}') if x in ('machine.txt', 'unknown.txt')]
        expect(a, a.on == (not faults) and left == ([] if faults else ['machine.txt']))
    a = Account(faults='lost').run('launch.sh')
    a.set('faults', '')
    a.set('console', DONE)
    a.run('collect.sh', None)
    expect(a, a.code == 0 and not a.on, 'complete')
    # the same commands pasted twice; and a launch refused by AWS leaves nothing behind, so it can be tried again
    a = Account().run('launch.sh')
    a.set('state', 'terminated')
    a.run('launch.sh')
    expect(a, a.code == 1 and not a.on and len(a.asked) == 1, 'FERMO', COLLECT)
    a = Account(faults='full').run('launch.sh')
    a.set('faults', '')
    a.run('launch.sh')
    expect(a, a.code == 0 and a.on, 'CORSA PARTITA')
    yield


def collect_cases():
    # over: results shown, nothing left
    for state in ('running', 'terminated', 'forgotten'):
        a = Account(state=state, console=DONE, minutes=200, alarm=True)
        if state == 'forgotten':
            os.makedirs(f'{a.dir.name}/home/fnx-vl-1')
            a.set('home/fnx-vl-1/machine.txt', 'i-0new\n')
            a.set('console-old', DONE)
        a.run('collect.sh', None)
        expect(a, a.code == 0 and not a.on and not a.alarm, 'FNX|NUMBER|11.2 kHz', 'righe arrivate 4 di 4: complete', 'ancora accese: 0')
        yield
    a = Account(state='running', console=DONE.replace('FNX|files|6 at the commit|0min\n', ''), minutes=200, alarm=True).run('collect.sh', None)
    expect(a, not a.on, 'righe arrivate 3 di 4: NON TORNANO')
    a = Account(state='running', console=DONE.replace(SHA[:12], 'f' * 12), minutes=200, alarm=True).run('collect.sh', None)
    expect(a, not a.on, 'ALTRA CORSA')
    a = Account(state='running', console=DONE, minutes=200, alarm=True, faults='no-latest', old=DONE).run('collect.sh', None)
    expect(a, a.code == 0 and not a.on, 'complete')
    yield
    # not over: left alone, and always the command to paste again
    for minutes in (0, START + 4, START + 6, EARLY, LAST - 1, LAST + 1, CEILING + START - 1):
        for faults in ('', 'no-latest', 'no-launch-time', 'warning'):
            a = Account(state='running', console=STARTED, minutes=minutes, alarm=True, faults=faults).run('collect.sh', None)
            expect(a, a.code == 0 and a.on and a.alarm, 'NON ANCORA FINITA', COLLECT)
        yield
    a = Account(state='running', console=SILENT, minutes=START, alarm=True).run('collect.sh', None)
    expect(a, a.on and a.alarm, 'NON ANCORA FINITA')
    a = Account(state='running', console=STARTED + 'FNX|stage|final|rc=0|FNX|END|\n', minutes=200, alarm=True).run('collect.sh', None)
    expect(a, a.on, 'NON ANCORA FINITA')              # the word END inside another line is not the end
    for faults in ('list-fails', 'state-fails', 'all-fail'):
        a = Account(state='running', console=DONE, minutes=200, alarm=True, faults=faults).run('collect.sh', None)
        expect(a, a.code == 1 and a.on and a.alarm, COLLECT)
        yield
    # no brakes on the machine, or too old: off in any case
    for minutes, console, text in ((START + 6, SILENT, 'non è mai partita'), (CEILING + START + 1, STARTED, 'oltre il tetto'), (CEILING + START + 1, SILENT, '')):
        a = Account(state='running', console=console, minutes=minutes, alarm=True).run('collect.sh', None)
        expect(a, a.code == 0 and not a.on and not a.alarm, 'SPENGO COMUNQUE', text, 'non è arrivata alla fine')
    # termination refused: the alarm stays, and the person knows
    a = Account(state='running', console=DONE, minutes=200, alarm=True, faults='terminate-fails').run('collect.sh', None)
    expect(a, a.code == 1 and a.on and a.alarm, 'può essere ancora accesa', COLLECT, 'FNX|NUMBER|11.2 kHz')
    a = Account(state='none').run('collect.sh', None)
    expect(a, a.code == 0, 'Non c\'è niente da spegnere')
    # a first collection half way, then AWS gives only an older console: the richer copy stays
    a = Account(state='running', console=STARTED + 'FNX|x|\n' * 5, minutes=100, alarm=True).run('collect.sh', None)
    a.set('state', 'terminated')
    a.set('console-old', STARTED)
    a.run('collect.sh', None)
    expect(a, a.out.count('FNX|x|') == 5, 'non è arrivata alla fine')
    yield


def user_data():
    a = Account().run('launch.sh', FNX_SOLO_USERDATA='1')
    path = a.out.split('solo user-data: ')[1].strip()
    text = open(path).read()
    assert len(text.encode()) < 16000 and text.index('shutdown -h +$CEILING_MIN') < text.index('poweroff -f') < text.index('on_machine.sh -o')
    sums = re.search(r'FNX_SUMS="(.*?)"', text)[1].strip(';').split(';')
    extra = re.search(r'FNX_EXTRA="(.*?)"', text)[1].strip(';').split(';')
    assert len(sums) == 6 and [x.split('/')[-1] for x in extra] == ['all-cores-97.hex', 'allcores.py', 'allcores.awk']
    for h, f in (x.split() for x in sums + extra):
        assert hashlib.sha256(open(f'{ROOT}/{f}', 'rb').read()).hexdigest() == h, f
    assert hashlib.sha256(open(f'{HERE}/on_machine.sh', 'rb').read()).hexdigest() in text
    # the last stage takes no minute from the others and does not move the ceiling
    assert [int(LIMITS[x + '_MIN']) for x in ('SETUP_END', 'BUILD_END', 'SCAN_END', 'SELECT_END', 'OPTIONS_END', 'FINAL_END', 'LAST', 'CEILING', 'START')] \
        == [25, 125, 165, 195, 250, 283, 290, 330, 15]
    yield


def count(cases):
    return sum(1 for _ in cases())


with ThreadPoolExecutor(3) as pool:
    print('fake AWS: all cases hold, groups', list(pool.map(count, (launch_cases, collect_cases, user_data))))
sys.exit(0)
