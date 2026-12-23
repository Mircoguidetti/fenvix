"""raccogli.sh in every situation a person can run it in, with a fake `aws`: whatever happens, the last words say what to do.

The situations are all the combinations of: minutes since the machine was started, folders left in the home, state of the machine, how far the run is, and
which AWS calls fail. What must hold is written once, in `check`, not case by case.

Usage: python3 test_collect.py
"""
import datetime
import glob
import itertools
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from zoneinfo import ZoneInfo

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..', '..'))
SHA = '0123456789abcdef0123456789abcdef01234567'
COMMAND = f'export FNX_SHA={SHA}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/{SHA}/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash'
NEW, OLD = 'i-0new', 'i-0old'
LIMITS = dict(re.findall(r'^(\w+)=(\d+)$', open(os.path.join(HERE, 'tetto.sh')).read(), re.M))
CEILING, LIMIT, SOON = (int(LIMITS[x]) for x in ('TETTO_MIN', 'LIMITE_MIN', 'PRESTO_MIN'))

# state, launch, console: files in $S; "failing" says which calls get an AWS error
FAKE_AWS = r'''#!/bin/bash
echo "$*" >> $FAKE/calls
kind=other
case "$*" in *describe-instances*--instance-ids*State*) kind=state;; *describe-instances*LaunchTime,InstanceId,State*) kind=list;; *describe-instances*LaunchTime*) kind=launch;;
  *describe-instances*length*) kind=count;; *get-console-output*) kind=console;; *terminate-instances*) kind=terminate;; esac
f=$(cat $FAKE/failing); case "$f" in all|$kind) exit 255;; list-once) [ $kind = list ] && { echo none > $FAKE/failing; exit 255; };; esac
state=$(cat $FAKE/state)
case $kind in
  state) case $state in forgotten|none-listed) false;; esac || { echo "InvalidInstanceID.NotFound" >&2; exit 254; }; case "$*" in *i-0old*) echo terminated;; *) echo $state;; esac;;
  list) [ "$state" = none-listed ] && exit 0; printf '2026-12-20T08:00:00+00:00\ti-0old\t%s\n' "$(cat $FAKE/old)"; [ "$state" = forgotten ] || printf '%s\ti-0new\t%s\n' "$(cat $FAKE/launch)" $state;;
  launch) cat $FAKE/launch;;
  count) case $state in running|stopped) echo 1;; *) echo 0;; esac;;
  console) case "$*" in *i-0old*) echo None;; *) cat $FAKE/console;; esac;;
  terminate) echo terminated > $FAKE/state;;
  *) case "$*" in *length*) echo 0;; esac;;
esac
'''
UNFINISHED = f'boot\nFNX|INIZIO|2026-12-24T18:00:00Z|m7i|commit={SHA[:12]}|16 cpu\nFNX|build_inizio|60min|massimo 960min\n'
CONSOLE = {'finished': UNFINISHED + 'FNX|FINE|600min|build=codice_0|righe=3|errori=0\n', 'unfinished': UNFINISHED, 'silent': 'boot\n'}
FOLDERS = {'empty': [], 'same run': [NEW], 'older run': [OLD], 'both': [NEW, OLD]}       # the last one is the newest folder


def run(minutes, folders, state, console, failing, old='terminated'):
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(f'{d}/bin')
        os.makedirs(f'{d}/home')
        for name, text in (('aws', FAKE_AWS), ('sleep', '#!/bin/sh\n')):
            with open(f'{d}/bin/{name}', 'w') as f:
                f.write(text)
            os.chmod(f'{d}/bin/{name}', 0o755)
        launch = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0) - datetime.timedelta(minutes=minutes)
        for name, text in (('state', state), ('launch', launch.isoformat()), ('console', CONSOLE[console]), ('failing', failing), ('calls', ''), ('old', old)):
            with open(f'{d}/{name}', 'w') as f:
                f.write(text)
        for i, machine in enumerate(FOLDERS[folders]):
            os.makedirs(f'{d}/home/fnx-v4-{i}')
            with open(f'{d}/home/fnx-v4-{i}/istanza.txt', 'w') as f:
                f.write(machine + '\n')
            os.utime(f'{d}/home/fnx-v4-{i}/istanza.txt', (i, i))
        env = {**os.environ, 'FAKE': d, 'HOME': f'{d}/home', 'PATH': f'{d}/bin:{os.environ["PATH"]}', 'FNX_SHA': SHA, 'FNX_LOCALE': ROOT}
        out = subprocess.run(['bash', os.path.join(HERE, 'raccogli.sh')], env=env, capture_output=True, text=True, timeout=100).stdout
        with open(f'{d}/state') as f, open(f'{d}/calls') as g:
            files = glob.glob(f'{d}/home/fnx-v4-*/righe-*.txt')
            return out, launch, f.read().strip(), g.read(), {os.path.basename(x): open(x).read() for x in files}


def check(minutes, folders, state, console, failing):
    out, launch, after, calls, files = run(minutes, folders, state, console, failing)

    def hour(m):
        return (launch + datetime.timedelta(minutes=m)).astimezone(ZoneInfo('Europe/Rome')).strftime('%d/%m alle %H:%M')
    assert not re.search(r'terminate-instances.*i-0old', calls), 'touched the older run'
    if after == 'running' or failing == 'all':
        assert out.rstrip().endswith(COMMAND), 'the last words are not the command'
    if after == 'running' and failing not in ('all', 'list', 'state', 'launch', 'terminate'):
        assert (minutes < CEILING) == (f'Il {hour(CEILING)} la macchina si cancella da sola' in out), 'the last hour is missing, or past'
        when = min(max(minutes + 90, SOON), LIMIT)              # the script may be a minute late
        said = ['rilancia subito questo comando'] if minutes >= LIMIT else ['fra 10 minuti'] if failing == 'console' else [f'il {hour(m)}. Ora limite: {hour(LIMIT)}.' for m in (when, min(when + 1, LIMIT))]
        assert any(x in out for x in said), 'wrong hour'
    if after == 'running' and failing in ('state', 'launch', 'list'):
        assert re.search('NON LETTO|non letta', out), 'an AWS error is not said'
    works = failing in ('none', 'list-once', 'count', 'launch')
    if state == 'running' and console == 'finished' and works:
        assert after == 'terminated' and 'righe FNX arrivate 3 di 3: complete' in out and CONSOLE[console][5:] in out, 'a finished run is not collected'
        assert files.get(f'righe-{NEW}.txt') == CONSOLE[console][5:], 'the file to download is not the run'
    if state == 'running' and console == 'unfinished' and minutes < CEILING:
        assert after == 'running', 'a run at work was stopped'
    if state == 'running' and minutes > CEILING + 15 and failing == 'none':
        assert after == 'terminated', 'left on beyond the ceiling'
    if works:                                                   # the last one that AWS knows, or else the newest folder
        last = {'forgotten': OLD, 'none-listed': (FOLDERS[folders] or ['nessuna'])[-1]}.get(state, NEW)
        assert f'macchine: {last}\n' in out, 'wrong machine'
        assert (last == 'nessuna') == ('non si rilancia la sintesi' in out) != ('file completi in' in out), 'no run found, and it does not say so'


def main():
    cases = [c for c in itertools.product((10, 120, 600, 1000, 1060, 1120), FOLDERS, ('running', 'terminated', 'forgotten', 'none-listed'), CONSOLE,
                                          ('none', 'all', 'list', 'list-once', 'state', 'launch', 'count', 'console', 'terminate'))
             if c[2] == 'running' or c[0] == 600 and c[4] in ('none', 'all', 'list')]

    def one(case):
        try:
            check(*case)
        except AssertionError as e:
            return f'{case}: {e}'
        return None
    with ThreadPoolExecutor(4) as pool:
        wrong = [x for x in pool.map(one, cases) if x]
    if f'macchine: {OLD}\n' not in run(600, 'same run', 'terminated', 'finished', 'none', old='running')[0]:
        wrong.append('an older machine still on is left there')
    print('\n'.join([*wrong[:20], f'raccogli.sh: {len(cases)} situations, {len(wrong)} wrong']))
    return bool(wrong)


if __name__ == '__main__':
    sys.exit(main())
