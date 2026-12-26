#!/usr/bin/env python3
"""One fault at a time in our files: at least one test must notice.   run_faults.py [--processes 4] [number | first-last ...]
Writes results/faults.txt when it does them all. Each fault: a copy of this folder, one text changed (it must be there exactly once), the tests
named next to it: a group of run_tests.py --quick, `aws:` and names of aws/tests/test_aws.py, or `job:` and one job of tests/replay_tests.py. A copy that does not build does not count as seen.
The faults that need real huge pages are in tests/huge_pages.sh. Before: see run_tests.py."""
import argparse
import concurrent.futures
import glob
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
M, P, R = 'host/mixed_platform.c', 'host/peers.c', 'host/replay.c'
COMMON, STORAGE, SAVE, MAKE, DELETE, LAUNCH, MACHINE, COLLECT, LIMITS = (f'aws/{n}.sh' for n in (
    'common', 'storage', 'save_dcp', 'make_afi', 'delete_afi', 'launch', 'on_machine', 'collect', 'limits'))
FAULTS = [
    # the platform
    (M, 'platform', 'if (fpga == m->real) return m->xs.host.p.read(m->xs.host.p.ctx, 0, reg);', '', 'the registers of the real one read from a fake'),
    (M, 'platform', 'if (fpga == m->real) m->xs.host.p.write(m->xs.host.p.ctx, 0, reg, v);\n  else ', '', 'the registers of the real one written in a fake'),
    (M, 'platform', 'if (m->xs.host.all != 1)', 'if (0)', 'a machine with more than one exchange accepted'),
    (M, 'platform', 'm->host.phys[j] == m->host.phys[i]', '0', 'two rings on the same page'),
    (M, 'platform', 'if (pa == 0 || pa % XS_PAGE != 0)', 'if (0)', 'physical address 0 accepted'),
    (M, 'platform', 'if (st.st_size != 0 && st.st_size != XS_PAGE)', 'if (0)', 'a page file of another length accepted'),
    (M, 'platform', '    if (m->fake_fd[i] >= 0) close(m->fake_fd[i]);\n', '', 'files left open'),
    (M, 'platform', '  int r = xs_close(&m->xs);                    /* first: until it is off, the real one writes in the pages of the fakes */\n', '  release_fakes(m); int r = xs_close(&m->xs);\n', 'the pages let go before the real one is off'),
    (M, 'platform', 'map_page(m, dir, i, ++file)', 'map_page(m, dir, i, (++file, i))', 'the files follow the number of the FPGA: more pages than are reserved'),
    (M, 'platform', 'm->host.n = m->host.all = c->participants;', 'm->host.n = m->host.all = c->participants - 1;', 'the last FPGA left out'),
    # the fakes
    (P, 'peers', 'if (p % bytes) return NULL;', '', 'an address that is not aligned accepted'),
    (P, 'peers', 'if (a < 9 || !bells) { s->bad_address++; return; }', '', 'registers never written: it turns on all the same'),
    (P, 'peers', '  if (is_on(f)) { f->reg[FNXS_R_ERRORS] |= PEERS_ERR_REFUSED; return; }\n', '', 'registers that change while it is on'),
    (P, 'peers', "if (v >> 48 != f->reg[FNXS_R_SESSION]) return;", '', 'a bell of an old session believed'),
    (P, 'peers', 'if (((tail - w->head) & MASK24) > ring_lines(f))', 'if (0)', 'an impossible tail believed'),
    (P, 'peers', 'if (ahead(head, w->freed) > ((w->tail - w->freed) & MASK24))', 'if (0)', 'an impossible head believed'),
    (P, 'peers', 'if (((w->tail - w->freed) & MASK24) + 1 + lines > ring_lines(f))', 'if (((w->tail - w->freed) & MASK24) + lines > ring_lines(f) + 8)', 'the ring written over'),
    (P, 'peers', 'put16(message + 2, f->reg[FNXS_R_SESSION]);', 'put16(message + 2, 1);', 'the session of the first time in every message'),
    (P, 'peers', 'put32(message + 4, w->tail | (uint32_t)me << 24);', 'put32(message + 4, w->tail);', 'the sender not written'),
    (P, 'peers', '  if (credits > 16) credits = 16;\n', '  if (credits > 15) credits = 15;\n  w->give_r += credits == 15;\n', 'a credit lost when there are many'),
    (P, 'peers', 'w->tail = (w->tail + 1 + lines) & MASK24;', 'w->tail = w->tail + 1 + lines;', 'a counter that does not wrap'),
    (P, 'peers', '(get32(t + 4) & MASK24) == w->head && ', '', 'a message of the lap before accepted if the CRC is right'),
    (P, 'peers', 'if (!good || ~fnxs_crc(sum, t, 64) != crc)', '(void)crc;\n    if (!good)', 'the CRC not looked at'),
    (P, 'peers', 'w->give[w->give_w++ % PEERS_CREDITS] = lot;', 'w->give[w->give_w++ % PEERS_CREDITS] = (uint16_t)(lot & 0xFF);', 'half the number of a lot lost in the credit'),
    (P, 'peers', '  if (active(f, f->bell_turn)) ring_bell(f, &f->way[f->bell_turn]);\n', '', 'the head never told when nothing is sent'),
    (P, 'platform', '  if (reg == FNXS_R_STATUS) return is_on(f) ?', '  if (reg == FNXS_R_STATUS) return 1 ?', 'never seen as stopped'),
    # the replay
    (R, 'platform', 'if (l->run != r->run)', 'if (0)', 'another run number accepted'),
    (R, 'platform', 'if (v != w[j])', 'if (0)', 'the words not compared'),
    (R, 'platform', 'for (int j = 0; j < t->entries; j++) {', 'for (int j = 0; j < t->entries - 1; j++) {', 'the last word not compared'),
    (R, 'platform', 'if (r->in_flight[m->lot] >= (int)r->rec->h.copies) break;', '', 'more copies than the program allows'),
    (R, 'platform', 'uint16_t number = (uint16_t)t->at_receiver', 'uint16_t number = (uint16_t)(p == FNXS_HOST ? (int)m->lot : t->at_receiver)', 'the lots of the host with the wrong number'),
    (R, 'platform', 'done = r->in_flight[i] == 0;', 'done = 1;', 'a credit that never comes back unseen'),
    (R, 'platform', ' || (uint64_t)ftell(f) != (uint64_t)start + r->bytes', '', 'a file longer or shorter than it says'),
    (R, 'platform', 'm->lot >= h->lots || ', '', 'a message of a lot that does not exist'),
    (R, 'platform', 'if (e) return wrong(r, "FPGA %d, a fake one,', 'if (0) return wrong(r, "FPGA %d, a fake one,', 'an impossible bell of the real FPGA unseen'),
    (R, 'platform', 'if (!s && round + 1 == rounds)', 'if (0)', 'one lot too many after the last round'),
    # the commands on AWS
    (LIMITS, 'aws:limits', 'CAP_MIN=1330', 'CAP_MIN=1500', 'a cap that the alarm of AWS cannot hold'),
    (COMMON, 'aws:launch_and_collect', '--evaluation-periods $((CAP_MIN / 5))', '--evaluation-periods $((CAP_MIN / 10))', 'the alarm counts half the time'),
    (COMMON, 'aws:launch_and_collect', 'automate:us-east-1:ec2:terminate', 'automate:us-east-1:ec2:stop', 'the alarm stops and does not terminate'),
    (COMMON, 'aws:launch_goes_wrong', '''[ "$(aws cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$1" --query 'length(MetricAlarms)' --output text)" = 1 ]''', 'true', 'the alarm not read back'),
    (STORAGE, 'aws:whole_life', 'BlockPublicAcls=true', 'BlockPublicAcls=false', 'a bucket that can be made public'),
    (STORAGE, 'aws:role_is_narrow', '"s3:PutObject\\"', '"s3:*\\"', 'a role that can read and delete'),
    (STORAGE, 'aws:whole_life', '    nothing_lost\n', '', 'a synthesis thrown away'),
    (STORAGE, 'aws:whole_life', '  [ "${FNX_SI:-}" = si ] ||', '  true ||', 'the role made without the yes'),
    (STORAGE, 'aws:not_ours', '  [ "$OUT" = $TAG_VALUE ] || die "esiste già un ruolo', '  true || die "esiste già un ruolo', "somebody else's role taken for ours"),
    (SAVE, 'aws:save_dcp_refuses', '[ "$GOT" = "$WANT" ] ||', 'true ||', 'the package not compared with its manifest'),
    (SAVE, 'aws:save_dcp_refuses,whole_life', "grep -qa 'pragma protect begin_protected' \"$f\" ||", 'true ||', 'sources in clear unseen'),
    (SAVE, 'aws:whole_life', ' --checksum-sha256 "$(base64_sha "$3")"', '', 'S3 does not check the file'),
    (MAKE, 'aws:afi_fails', '"$BUCKET" "$failed" "$now"', '"$BUCKET" "" ""', 'a new attempt that AWS takes for the old one'),
    (DELETE, 'aws:not_ours,whole_life', "ours() { must ec2 describe-fpga-images --owners self --filters Name=tag:$TAG,Values=$TAG_VALUE", 'ours() { must ec2 describe-fpga-images --owners self', "somebody else's image deleted"),
    (LAUNCH, 'aws:launch_and_collect,launch_goes_wrong', '  [ "${FNX_SPENDO:-}" = si ] ||', '  true ||', 'it spends without the yes'),
    (LAUNCH, 'aws:launch_and_collect,launch_goes_wrong', "  ours; [ -z \"$OUT\" ] || die \"c'è già", "  ours; true || die \"c'è già", 'a second machine next to the first'),
    (LAUNCH, 'aws:launch_and_collect,machine_brakes', 'shutdown -h +$CAP_MIN "f2 exchange: cap"', ':', 'the first inside brake missing'),
    (LAUNCH, 'aws:launch_and_collect,machine_brakes,machine_deaf', '; poweroff -f"', '"', 'the second inside brake missing'),
    (LAUNCH, 'aws:launch_and_collect', '--instance-initiated-shutdown-behavior terminate', '--instance-initiated-shutdown-behavior stop', 'the machine turns off but stays'),
    (LAUNCH, 'aws:launch_and_collect', '\\"DeleteOnTermination\\":true', '\\"DeleteOnTermination\\":false', 'the disk stays'),
    (LAUNCH, 'aws:launch_goes_wrong', '  if ! make_alarm "$ID"; then', '  make_alarm "$ID"; if false; then', 'it goes on without the outside brake'),
    (MACHINE, 'aws:machine_brakes', '|| { RESULT=time; break; }', '|| :', 'a run that lasts for ever'),
    (MACHINE, 'aws:machine_brakes', '|| { RESULT=stalled; break; }', '|| :', 'a stuck run goes on until the end'),
    (MACHINE, 'aws:machine_deaf', '  kill -KILL -- "-$1" 2>/dev/null\n', '', 'a program that ignores SIGTERM stays'),
    (MACHINE, 'aws:machine_without_s3', 's3 $((5 * MIN_S)) check "$FNX_BUCKET" && s3 $((5 * MIN_S)) put "$FNX_BUCKET" "$D/STARTED" "results/$FNX_RUN/STARTED" ||', 'true ||', '20 hours with nowhere to write'),
    (MACHINE, 'aws:machine_brakes,launch_and_collect', '&& shutdown -h +$OFF_AFTER_MIN "f2 exchange: done"', '&& true', 'the machine stays on after the end'),
    (MACHINE, 'aws:machine_files', '[ "$(sha256sum "$b" 2>/dev/null | cut -c1-64)" = "$h" ] ||', 'true ||', 'a file different from the commit'),
    (MACHINE, 'aws:results_are_not_lost,machine_without_s3', 'while [ $saved = no ] &&', 'while false &&', 'results lost at the first error of S3'),
    (COLLECT, 'aws:results_are_not_lost,launch_and_collect', '[ "$(sha256sum "$to/$file" | cut -c1-64)" = "$(value sha256 "$to/DONE")" ] ||', 'true ||', 'damaged results marked as collected'),
    (COLLECT, 'aws:collect_never_started', 'why="mai partita"', 'why=""', 'a machine that never started is left on'),
    (COLLECT, 'aws:collect_leaves_a_live_run', 'if [ $STARTED = no ] && [ $KNOWN = yes ]', 'if [ $STARTED = no ]', 'no answer from AWS taken for a run that never started'),
    (COMMON, 'aws:collect_leaves_a_live_run', '''|| grep -qF "results/$2/" <<<"$FILES"''', '', 'only the console believed: a live run is ended'),
    (COLLECT, 'aws:collect_leaves_a_live_run', 'load; BAD=0; OPEN=""', 'load; BAD=0; OPEN=""; find_bucket', 'a problem with the bucket leaves a machine on'),
    (COLLECT, 'aws:results_are_not_lost', '''elif grep -qxF "$dir/results.tar.gz" <<<"$all"; then''', 'elif false; then', 'whole results taken for a partial copy'),
    (COMMON, 'aws:not_ours', '[ "$OUT" = $TAG_VALUE ] || continue', 'true', "somebody else's bucket emptied: another tag"),
    (COMMON, 'aws:not_ours', '[ "$OUT" = 0 ] || continue', 'true', "somebody else's bucket emptied: no tag"),
    (MACHINE, 'aws:machine_archive', '"${@:2}"; [ $? -le 1 ]', '"${@:2}"; [ $? -le 0 ]', 'a file that changes while it is read loses the results'),
    (MACHINE, 'aws:machine_brakes', '''&& kill -KILL "${p#/proc/}" 2>/dev/null''', '', 'a process that left the group goes on'),
    (LAUNCH, 'aws:launch_goes_wrong', 'for i in 1 2 3 4; do                                                      # a lost', 'for i in 1; do   # a lost', 'the same machine asked for only once'),
    (LAUNCH, 'aws:launch_goes_wrong', '''  [ $KNOWN = yes ] || die "AWS non risponde''', '''  true || die "AWS non risponde''', 'a run ended because AWS did not answer'),
    (MAKE, 'aws:afi_again', 'now=$(date -u +%Y%m%d%H)', 'now=""', 'after deleting an image no new attempt is possible'),
    (MAKE, 'aws:afi_again', 'if [ "${FNX_RIPROVA:-}" = si ]; then die', 'if false; then die', 'it says to do what has already been done'),
    (STORAGE, 'aws:not_ours', '  [ "$OUT" = $TAG_VALUE ] || die "esiste già un profilo', '  true || die "esiste già un profilo', "somebody else's instance profile deleted"),
    (LAUNCH, 'aws:launch_goes_wrong', 'found=$(ours 2>/dev/null; echo "$OUT")', 'ours; found=$OUT', 'a machine that may be on, and nobody says it'),
    (COLLECT, 'aws:collect_with_two_buckets', 'signs "$id" "$run" "$5"', 'signs "$id" "$run" "${FNX_BUCKET:-$5}"', 'the signs of a run looked for in another bucket'),
    (COLLECT, 'aws:collect_does_not_know', 'if [ $LISTED = no ]; then', 'if false; then', 'not finished, says somebody who does not know'),
    # the replay and the fakes again: what a wrong FPGA does without a wrong value
    (R, 'platform', 'if (copies > r->rec->h.copies)', 'if (0)', 'an FPGA that ignores the credits unseen'),
    (R, 'platform', 'return who < 9 ? wrong(', 'return 0 ? wrong(', 'a last message that cannot be read unseen'),
    (R, 'platform', '== ~0ull ? wrong(r, "the board has failed") : 0', '== ~0ull ? (r->error[0] = 0) : 0', 'a board that has failed unseen'),
    (R, 'platform', 'if (p != r->real && r->peers->fpga[p].odd)', 'if (0)', 'a header with something where the contract wants 0 unseen'),
    (R, 'platform', '  r->keeper = next_one(r, &r->next_keeper, gets);', '  (void)gets;', 'nobody keeps the credits: an FPGA that ignores them goes by'),
    (R, 'platform', 'uint32_t copies = still_here(r, p, (uint32_t)i) + 1;', 'uint32_t copies = still_here(r, p, (uint32_t)i) + 2;', 'a right FPGA stopped'),
    (R, 'platform', '  uint64_t n = r->host->rereads;', '  uint64_t n = 0; return n;', 'the rereads not told'),
    (R, 'platform', '{\n  r->error[0] = 0;\n', '{\n', 'the error of the time before told again'),
    (R, 'job:broken 22 2 3', '  r->late = next_one(r, &r->next_late, sends);', '  r->late = -1; (void)sends;', 'nobody is late: an FPGA that does not wait for the lots goes by'),
    (R, 'job:broken 1 4 8', 'if (round % 2) { step', 'if (0) { step', 'no lot before the start: an FPGA that throws them away goes by'),
    (MACHINE, 'aws:machine_too_much', '[ "$full" -ge "$S3_LIMIT" ] || return 0', 'return 0', 'results over the limit of S3 all lost'),
    (MACHINE, 'aws:machine_too_much', '| sort -n)', '| sort -rn)', 'the small files and the logs stay out, not the big ones'),
    (COLLECT, 'aws:folder_too_small', '[ $((free)) -le $((OUT + 1000000)) ] || return 0', 'return 0', 'results that do not fit in the folder of CloudShell: a wrong message, and the alarm stays'),
    (COLLECT, 'aws:folder_too_small', 'if [ -n "${FNX_FOLDER:-}" ]; then', 'if false; then', 'results in a folder that vanishes marked as collected: the only copy may be deleted'),
    (COLLECT, 'aws:folder_too_small', '[ "${FNX_RISCARICA:-}" != "$run" ]; then\n      must s3api put', 'true; then\n      must s3api put', 'a run that is wanted again only marked, and not downloaded'),
    (COLLECT, 'aws:folder_too_small', 'must s3api delete-object --bucket "$BUCKET" --key "$dir/COLLECTED"', ':', 'a run wanted again stays marked: the only copy may be deleted'),
    (STORAGE, 'aws:delete_names_everything', '|| builds+="   $k"', '|| builds="   $k"', 'only one of the syntheses that would be lost is named'),
    (COMMON, 'aws:bucket_still_listed', 'elif ask s3api list-objects-v2 --bucket "$b" --max-keys 1', 'elif must s3api list-objects-v2 --bucket "$b" --max-keys 1', 'an error after everything has been deleted'),
    (R, 'platform', 'r->whole[p] + 1 >= k &&', 'r->whole[p] >= k &&', 'no lot comes early: an FPGA that uses it one Vcycle too soon goes by'),
    (R, 'job:broken 32 3 12', 'trial < REPLAY_TRIALS && trial % 2 == 0', '0', 'no wrong message: an FPGA that does not look at the CRC goes by'),
    (R, 'platform', 'trial < REPLAY_TRIALS && trial % 2 == 0', 'trial % 2 == 0', 'wrong messages also later in the run, where one that stays too long costs all of it'),
    (R, 'platform', 'r->last_moment = trial % 3 == 0;', '', 'no lot comes at the last moment: an FPGA that waits for more than it should goes by'),
    (R, 'platform', 'if (bells_untouched(r)) return -1;', '(void)bells_untouched;', 'the bells of the others written over, unseen'),
    (R, 'platform', 's = rings_untouched(r);', '(void)rings_untouched;', 'the rings of the others written over, unseen'),
    (R, 'platform', 'if (before && !(before & ARRIVED))', 'if (0)', 'the copies of a lot in another order, unseen'),
    (R, 'platform', '    memset(r->rung, 0, sizeof r->rung);\n', '', 'a right FPGA stopped after the exchange has been turned off and on'),
    (R, 'platform', '    memset(r->in_flight, 0, r->rec->h.lots * sizeof(int));\n', '', 'after a failed round, and off and on, the lots of then still on their way'),
    (R, 'platform', 'q = p == r->real ? h->n : 0;', 'q = p == r->real ? 8 : 0;', 'a write in the ring of an FPGA that is not there, unseen'),
    (R, 'platform', 'if (e) s = wrong(r, "errors 0x%x in register 4 of the real', 'if (0) s = wrong(r, "errors 0x%x in register 4 of the real', 'the errors of the real one unseen'),
    (P, 'peers', '  for (int i = 24; i < 32; i++) any |= t[i];\n', '', 'the free bytes of the header not looked at'),
    (R, 'job:broken early 2 18', 'r->wrong_credits = trial / 6 % 4 == 3;', '', 'no wrong message of credits alone: an FPGA that does not look at its CRC goes by'),
    (R, 'platform', 'r->moved[p][1] += 1 + l->lines;', '', 'the way of the position in the rings not counted'),
    (MACHINE, 'aws:machine_archive', '6 * MIN_S)) hourly', '6 * MIN_S)) last', 'an hourly copy without the biggest files in the place of a whole one'),
]


def stop_all(folder):
    """what a fault has left running: the processes born with this folder in their environment"""
    for p in glob.glob('/proc/[0-9]*'):
        try:
            if os.fsencode(folder + os.sep) in open(p + '/environ', 'rb').read():
                os.kill(int(p[6:]), signal.SIGKILL)
        except OSError:                                                        # gone, or not ours
            pass


def numbers(text):
    first, _, last = text.partition('-')
    return range(int(first), int(last or first) + 1)


def one(job):
    n, (path, group, old, new, name), build = job
    d = os.path.join(build, str(n))
    copy = os.path.join(d, 'lab', 'rtl-fpga', 'f2-exchange-prep')
    shutil.copytree(HERE, copy, ignore=shutil.ignore_patterns('__pycache__', 'results'))
    for x in os.listdir(LAB):
        if x != 'f2-exchange-prep':
            os.symlink(os.path.join(LAB, x), os.path.join(d, 'lab', 'rtl-fpga', x))
    p = os.path.join(copy, path)
    text = open(p).read()
    if text.count(old) != 1:
        return n, False, f'the text to change is there {text.count(old)} times'
    open(p, 'w').write(text.replace(old, new))
    env = dict(os.environ, F2X_BUILD=os.path.join(d, 'build'), TMPDIR=os.path.join(d, 'tmp'), JOBS='2')
    os.makedirs(env['TMPDIR'])
    env.pop('F2X_HOST', None)
    if group.startswith('aws:'):
        cmd = [sys.executable, os.path.join(copy, 'aws', 'tests', 'test_aws.py'), *group[4:].split(',')]
    elif group.startswith('job:'):
        cmd = [sys.executable, os.path.join(copy, 'tests', 'replay_tests.py'), *group[4:].split()]
    else:
        cmd = [sys.executable, os.path.join(copy, 'run_tests.py'), '--quick', '--processes', '2', group]
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, env=env, timeout=900)
    except subprocess.TimeoutExpired:
        return n, False, 'the tests never end'
    finally:
        stop_all(d)
    first = next((x for x in r.stdout.splitlines() if x.startswith('FAIL')), '')
    if r.returncode == 0:
        return n, False, 'every test passes'
    if not first or 'does not build' in r.stdout + r.stderr:
        return n, False, 'it does not build, or the tests do not run: ' + (r.stderr + r.stdout)[-300:]
    return n, True, re.sub(r'\s+', ' ', first)[5:240].replace(d, '')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('numbers', nargs='*', type=numbers)
    a = p.parse_args()
    chosen = {i for r in a.numbers for i in r}
    t0, lines, unseen = time.time(), [], 0
    jobs = [(i, f) for i, f in enumerate(FAULTS, 1) if not chosen or i in chosen]
    with tempfile.TemporaryDirectory(prefix='f2x-faults-') as build, concurrent.futures.ThreadPoolExecutor(a.processes) as e:
        for n, seen, why in e.map(one, [(i, f, build) for i, f in jobs]):
            unseen += not seen
            path, group, _o, _n, name = FAULTS[n - 1]
            lines.append(f'{"seen  " if seen else "UNSEEN"} {n:3} {os.path.basename(path)}, {group}: {name}  <- {why}')
            print(lines[-1], flush=True)
    lines.append(f'{len(jobs) - unseen} faults seen of {len(jobs)}, {time.time() - t0:.0f} s with {a.processes} processes')
    print(lines[-1])
    if not a.numbers:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        open(os.path.join(HERE, 'results', 'faults.txt'), 'w').write('\n'.join(lines) + '\n')
    return unseen != 0


if __name__ == '__main__':
    raise SystemExit(main())
