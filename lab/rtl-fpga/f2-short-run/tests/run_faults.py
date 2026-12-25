#!/usr/bin/env python3
"""One fault at a time in a copy of our files: the named tests of run_tests.py must see it. Same needs as run_tests.py.
  run_faults.py [numbers, such as 3,7,40-] [--save]        --save (all of them only): writes results/faults.txt"""
import concurrent.futures
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.realpath(__file__))
KIT = os.path.dirname(HERE)
LAB = os.path.dirname(KIT)
ROOT = os.path.dirname(os.path.dirname(LAB))
FAULTS = [  # (file, text that is there once, text put in its place, the tests that must see it)
    # launch.sh
    ('aws/launch.sh', '[ "${FNX_SPENDO:-}" = si ] ||', 'true ||', 'launch_price_first'),
    ('aws/launch.sh', 'ours; [ -z "$OUT" ] || die "c\'è già', 'ours; true || die "c\'è già', 'launch_twice'),
    ('aws/launch.sh', '"${args[@]}" --query', '"${args[@]}" --client-token "x$i" --query', 'launch_lost_answer'),
    ('aws/launch.sh', '''ID=$(grep -m1 -xE 'i-[0-9a-f]+' <<<"$out") && {''', 'false && {', 'launch_lost_answer'),
    ('aws/launch.sh', 'if ! make_alarm "$ID"; then', 'make_alarm "$ID"; if false; then', 'launch_alarm_refused'),
    ('aws/launch.sh', '*InsufficientInstanceCapacity*|*Unsupported*) echo', '*Unsupported*) echo', 'launch_no_room'),
    ('aws/launch.sh', '--instance-initiated-shutdown-behavior terminate', '--instance-initiated-shutdown-behavior stop', 'launch_role'),
    ('aws/launch.sh', '"ResourceType=volume,Tags=[{Key=$TAG,Value=$TAG_VALUE}]"', '"ResourceType=volume,Tags=[{Key=x,Value=$TAG_VALUE}]"', 'launch_role'),
    ('aws/launch.sh', '  terminate "$ID" && { echo "NON FATTA', '  true && { echo "NON FATTA', 'launch_never_starts'),
    ('aws/launch.sh', 'known=yes || known=no', 'known=yes || known=yes', 'launch_silent_console'),
    ('aws/launch.sh', 'shutdown -h +$CAP_MIN "short run: cap"\n', '', 'whole_turn'),
    ('aws/launch.sh', 'nohup bash -c "sleep', 'true bash -c "sleep', 'whole_turn'),
    ('aws/launch.sh', '= $h ] && exec bash', '!= x ] && exec bash', 'machine_changed_file'),
    # common.sh
    ('aws/common.sh', '--threshold 0', '--threshold 1', 'alarm_works'),
    ('aws/common.sh', '--period 300', '--period 60', 'alarm_works'),
    ('aws/common.sh', 'ec2:terminate &&', 'ec2:stop &&', 'alarm_works'),
    ('aws/common.sh', 'Name=InstanceId,Value=$1', 'Name=InstanceId,Value=i-0', 'alarm_works'),
    ('aws/common.sh', ' && aws ec2 wait instance-terminated --instance-ids "$1" &&\n    [ "$(aws ec2 describe-instances --instance-ids "$1" --query \'Reservations[0].Instances[0].State.Name\' --output text)" = terminated ] || return 1', ' || return 1', 'launch_never_starts,collect_stubborn'),
    ('aws/common.sh', '  die "AWS non ha risposto', '  OUT=""; return 1; die "AWS non ha risposto', 'collect_no_answer'),
    # on_machine.sh
    ('aws/on_machine.sh', r'\|thread=8\|barriere=$BARRIERS', r'\|thread=[0-9]+\|barriere=[0-9]+', 'machine_barrier_arguments'),
    ('aws/on_machine.sh', 'timeout -k 5 $left stdbuf -oL "$D/barriera"', 'timeout -k 5 $left "$D/barriera"', 'machine_barrier_time'),
    ('aws/on_machine.sh', 'timeout -k 5 $left stdbuf', 'stdbuf', 'machine_barrier_time'),
    ('aws/on_machine.sh', 'limit "$MEASURE_MIN" stdbuf -oL $MEASURE', 'stdbuf -oL $MEASURE', 'machine_measure_hangs'),
    ('aws/on_machine.sh', 'tempo finito"; return; }', 'tempo finito"; end barrier; }', 'machine_barrier_time'),
    ('aws/on_machine.sh', 'barrier; awscli; pages; fakes\n', 'awscli; pages; fakes\n', 'whole_turn'),
    ('aws/on_machine.sh', '[ $SDK = si ]; then', '[ $SDK = si ] || end sdk; then', 'machine_no_network'),
    ('aws/on_machine.sh', '= "$h" ] || {', '!= x ] || {', 'machine_changed_file'),
    ('aws/on_machine.sh', 'if [ $off -lt $cap ]; then', 'if true; then', 'machine_late'),
    ('aws/on_machine.sh', "+ 1))|errors=", "))|errors=", 'whole_turn'),
    ('aws/on_machine.sh', '--checksum-sha256 "$(printf', '--checksum-crc32 "$(printf', 'machine_aws_command'),
    ('aws/on_machine.sh', '*"Unknown options"*) knows=no', '*"Unknown options"*) knows=si', 'machine_aws_command'),
    ('aws/on_machine.sh', 'PATH=$PATH0 type -P aws', 'type -P aws', 'machine_aws_command'),
    ('aws/on_machine.sh', '[ $rc = 0 ] && [ "$n" -ge 9 ] ||', 'true ||', 'machine_pages'),
    ('aws/on_machine.sh', 'sysctl -q vm.nr_hugepages=0\n', '\n', 'whole_turn'),
    ('aws/on_machine.sh', '[ $a = 0 ] || say', 'true || say', 'machine_pages'),
    ('aws/on_machine.sh', '[ $b = 0 ] || say', 'true || say', 'machine_pages'),
    ('aws/on_machine.sh', '[ $others = no ] && { measure --solo M8,M6; others=yes; }', '', 'whole_turn'),
    ('aws/on_machine.sh', 'setpci -s "$DBDF" 4.w=6;', '', 'whole_turn'),
    ('aws/on_machine.sh', 'measure --base 0x1100 --ocl 0x2000=0x8 --solo', 'measure --solo', 'machine_pcim_broken'),
    ('aws/on_machine.sh', '--membind=$other', '--membind=$nf', 'machine_two_nodes'),
    # collect.sh
    ('aws/collect.sh', 'if complete; then cp "$W/console.txt" "$W/results.txt";', 'if false; then', 'alarm_works'),
    ('aws/collect.sh', '[ "$(rows "$W/console.txt")" -ge "$want" ]; }', ':; }', 'collect_lost_lines'),
    ('aws/collect.sh', 'write_verdict() { [ -s "$W/verdict" ] ||', 'write_verdict() { false ||', 'page_closed,sweep'),
    ('aws/collect.sh', '  write_verdict "$1"\n  state\n', '  state\n', 'collect_never_started'),
    ('aws/collect.sh', 'terminate "$ID" || { echo', 'terminate "$ID" || false && { echo', 'collect_stubborn'),
    ('aws/collect.sh', '-lt $((TEST_NEEDS_MIN * 60)) ]; then', '-lt 0 ]; then', 'alarm_too_late'),
    ('aws/collect.sh', '[ $rc != 0 ] || break\n    [ $rc = 1 ] &&', 'break\n    [ $rc = 1 ] &&', 'alarm_not_ready,alarm_no_measures'),
    ('aws/collect.sh', '[ $? = 3 ] || break', 'break', 'sweep'),
    ('aws/collect.sh', '[ $rc = 3 ] || return 1\n', 'true\n', 'alarm_not_read'),
    ('aws/collect.sh', 'UNKNOWN+=" $ID"; ', '', 'collect_unknown'),
    ('aws/collect.sh', '[ $KNOWN = yes ] && ', '', 'collect_never_started'),
    ('aws/collect.sh', '[ "${FNX_COMUNQUE:-}" = si ] && why=', 'why=', 'collect_lost_lines'),
    ('aws/collect.sh', 'elif [ $age -ge $((CAP_MIN + START_MAX_MIN)) ]; then', 'elif false; then', 'collect_running'),
    ('aws/collect.sh', "lo rifaccio\"; make_alarm \"$ID\"", "lo rifaccio\"; true", 'collect_running'),
    ('aws/collect.sh', '  ours; ids=$OUT\n', '  ids=\n', 'collect_other'),
    ('aws/collect.sh', 'exit $BAD', 'exit 0', 'collect_stubborn'),
    ('aws/collect.sh', '[ $STATE = gone ] && [ -s "$W/history.json" ]; then', 'false; then', 'page_closed_and_late'),
    ('aws/collect.sh', ' && [ -s "$W/history.json" ]; then', '; then', 'page_closed_and_late'),
    ('aws/collect.sh', 'lo faccio adesso"; make_alarm "$ID"', 'lo faccio adesso"; true', 'alarm_missing'),
    ('aws/collect.sh', '[ -n "$on" ] || [ "$OUT" = 0 ] || {', 'true || {', 'collect_disk'),
    ('aws/collect.sh', 'only_one collect.sh; ', '', 'two_pages'),
    ('aws/launch.sh', '; only_one launch.sh', '', 'two_pages'),
    ('aws/common.sh', '[ "${AWS_REGION:-us-east-1}" = us-east-1 ] ||', 'true ||', 'other_region'),
    # judge.py
    ('aws/judge.py', "    if last and state == 'shutting-down':", "    if False:", 'alarm_slow'),
    ('aws/judge.py', "    if not ours and not after:  ", "    if False:  ", 'page_closed_before'),
    ('aws/judge.py', "(ACTION, 'AWS_EC2.InstanceId.Terminate')", "(ACTION,)", 'alarm_other_text'),
    ('aws/judge.py', "'AlarmActions': [ACTION], ", '', 'alarm_not_ready'),
    ('aws/judge.py', "'Threshold': 0.0,", '', 'alarm_not_ready'),
    ('aws/judge.py', "if actions(history) or a.get('StateValue') == 'ALARM':", "if a.get('StateValue') == 'ALARM':", 'alarm_fired_before'),
    ('aws/judge.py', "    if a.get('StateValue') != 'OK':\n", "    if False:\n", 'alarm_not_ready'),
    ('aws/judge.py', "    if not points:\n", "    if False:\n", 'alarm_no_measures'),
    ('aws/judge.py', "and why == 'Client.InstanceInitiatedShutdown':", "and why == 'x':", 'alarm_dead_and'),
    ('aws/judge.py', "and why == 'Client.UserInitiatedShutdown' and in_time:", "and in_time:", 'alarm_odd'),
    ('aws/judge.py', "'Client.UserInitiatedShutdown' and in_time:", "'Client.UserInitiatedShutdown':", 'alarm_by_hand'),
    ('aws/judge.py', "if 'Succeeded' in after and state == 'terminated':", "if 'Succeeded' in after:", 'alarm_lies'),
    ('aws/judge.py', "if 'Failed' in after and 'Succeeded' not in after:", "if False:", 'alarm_fails'),
    ('aws/judge.py', "if not ours and not after and state == 'running':", "if False:", 'alarm_ignored'),
    ('aws/judge.py', "    if h is None:\n", "    h = h or {}\n    if h is None:\n", 'alarm_not_read'),
    ('aws/judge.py', "    if state == 'terminated':\n", "    if after and state == 'terminated':\n", 'alarm_no_action'),
    # the times, the costs, the numbers
    ('aws/limits.sh', 'HOLD_MIN=90', 'HOLD_MIN=25', 'static,alarm_works'),
    ('aws/limits.sh', 'SDK_MIN=10', 'SDK_MIN=40', 'static'),
    ('aws/cost.awk', '198 / 60', '298 / 60', 'static'),
    ('compare.py', "good = n is not None and round(lo) <= n <= round(hi)", "good = n is not None", 'compare'),
    ('compare.py', "if call and p[2] == 'errori=0':", "if call:", 'compare'),
    ('compare.py', "'basta' if b <= heavy else", "'basta' if b <= light else", 'compare'),
    ('compare.py', r'attiva\|thread=8', r'attiva\|thread=\d+', 'compare'),
    ('compare.py', "'INCOMPLETO: {there}", "'x: {there}", 'compare'),
    ('compare.py', "(5.5 * khz)", "(3 * khz)", 'compare'),
    ('compare.py', "if kv.get('base') == '0x0' else None", "", 'compare'),
    ('compare.py', "ours = '|base=0x0|' in line", "ours = True", 'compare'),
    ('expected.txt', 'M1 beat=1|', 'M1 beat=1|1', 'compare'),
]


def one(job):
    n, (name, old, new, tests) = job
    d = tempfile.mkdtemp(prefix='fnx-fault-')
    try:
        lab = os.path.join(d, 'lab', 'rtl-fpga')
        for x in ('f2-short-run', 'fase3a', 'exchange-shell', 'f2-exchange-prep', 'scambio-pcim', 'lr10-fnxir/risultati'):
            shutil.copytree(os.path.join(LAB, x), os.path.join(lab, x), ignore=shutil.ignore_patterns('__pycache__', 'results'))
        path = os.path.join(lab, 'f2-short-run', name)
        text = open(path).read()
        assert text.count(old) == 1, f'{name}: {old!r} is there {text.count(old)} times'
        open(path, 'w').write(text.replace(old, new))
        names = [x for x in tests.split(',') if x != 'sweep']
        r = subprocess.run([sys.executable, os.path.join(lab, 'f2-short-run', 'tests', 'run_tests.py'), *(names or ['static']), '--processes', '2', *(['--sweep'] if 'sweep' in tests else [])],
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env={**os.environ, 'GIT_DIR': os.path.join(ROOT, '.git'), 'GIT_WORK_TREE': d})
        seen = [x.split()[1].rstrip(':') for x in r.stdout.splitlines() if x.startswith('FAIL')]
        if not seen and r.returncode:
            return n, False, f'BROKEN  {name}: {old[:70]!r}: {r.stdout[-500:]}'
        return n, bool(seen), f'{"seen  " if seen else "MISSED"}  {name}: {" ".join(old.split())[:70]} -> {" ".join(new.split())[:50] or "nothing"}: {", ".join(seen) or tests}'
    except AssertionError as e:
        return n, False, f'BROKEN  {e}'
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main():
    wanted = next((a for a in sys.argv[1:] if a[0].isdigit()), '0-')
    ranges = [(x.split('-') * 2)[:2] if '-' not in x else x.split('-') for x in wanted.split(',')]
    jobs = [(n, f) for n, f in enumerate(FAULTS) if any(int(lo) <= n <= int(hi or len(FAULTS)) for lo, hi in ranges)]
    with concurrent.futures.ThreadPoolExecutor(6) as pool:
        out = []
        for n, seen, text in pool.map(one, jobs):
            out.append((seen, text))
            print(n, text, flush=True)
    last = f'{sum(s for s, _ in out)} of {len(out)} faults seen'
    print(last)
    if '--save' in sys.argv and wanted == '0-':
        os.makedirs(KIT + '/results', exist_ok=True)
        open(KIT + '/results/faults.txt', 'w').write('\n'.join([t for _, t in out] + [last]) + '\n')
    return not all(s for s, _ in out)


if __name__ == '__main__':
    raise SystemExit(main())
