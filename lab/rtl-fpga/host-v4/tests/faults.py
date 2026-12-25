"""Test 7: an error is put in a copy of our sources, one at a time, and the test named beside it must see it.
The copy is outside the repository; the sources are not touched.

Usage: python3 faults.py [--only TEXT…] [--processes 4]     (TEXT: a piece of the name of the fault or of its test)"""
import argparse
import concurrent.futures
import os
import shutil
import signal
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
HOST = os.path.dirname(HERE)
WORK = os.path.join(os.environ.get('HOST_V4_BUILD', '/tmp/host-v4'), 'faults')
TESTS = {'loader': ['loader.py', '--only', 'edges', 'storms', 'machine', '--processes', '1'],
         'runs': ['runs.py', '--sequences', '160', '--first', '20000', '--processes', '1']}
# name, test, file, text, instead (the text must be there exactly once)
FAULTS = [
    ('only one period of the calendar', 'loader', 'image.c', 'if (periods++ && (delay == before || delay < V + s[0].when)) break;', 'periods++; break;'),
    ('queue margin without DT', 'loader', 'image.c', 'free_after = V4_QUEUE_MARGIN + v->size.DT', 'free_after = V4_QUEUE_MARGIN'),
    ('queue margin one less', 'loader', 'image.c', 'free_after = V4_QUEUE_MARGIN + v->size.DT', 'free_after = V4_QUEUE_MARGIN - 1 + v->size.DT'),
    ('a set forgets when it grows', 'loader', 'check.c', 'for (size_t i = 0; i < s->cap; i++) if (s->x[i]) TRY(put(v, &z, s->x[i], fresh));', ''),
    ('use of the memory not noted', 'loader', 'check.c', 'if (i->op == OP_LLD || i->op == OP_LST) me->uses_memory = 1;', ''),
    ('deadline one more', 'loader', 'check.c', '"scadenza", 0, p->vcpl - 1,', '"scadenza", 0, p->vcpl,'),
    ('conditions seen badly', 'loader', 'check.c', 'seen |= 1u <<', 'seen = 1u <<'),
    ('warning of the most', 'loader', 'image.c', 'else if (most > V)', 'else if (most >= V)'),
    ('warning of the least', 'loader', 'image.c', 'if (least > V)', 'if (least >= V)'),
    ('one attempt', 'loader', 'backend.c', '#define ATTEMPTS 3', '#define ATTEMPTS 1'),
    ('no reset before loading', 'loader', 'backend.c', 'if (!v->clean) TRY(v->port.reset(v->port.x, v->err));', ''),
    ('sizes not compared', 'loader', 'backend.c', 'if (memcmp(&s, &v->size, sizeof s))', 'if (0)'),
    # where things are
    ('registers without the two places', 'runs', 'places.c', '? r ^ (uint32_t)(k & 1) : r', '? r : r'),
    ('mailbox of the other cycle', 'runs', 'places.c', '.place + (k & 1))};', '.place + (~k & 1))};'),
    ('only one mailbox per word', 'runs', 'places.c', 'low++, n++)', 'low = v->nmail, n++)'),
    ('held inputs in one copy', 'runs', 'backend.c', 'two, 2, err));', 'two, 1, err));'),
    ('cycle not written', 'runs', 'backend.c', 'const uint64_t low = (uint32_t)j,', 'const uint64_t low = (uint32_t)j ^ 2,'),
    ('run number not written', 'runs', 'backend.c', 'const uint64_t low = (uint32_t)j, run = v->run;', 'const uint64_t low = (uint32_t)j, run = v->run + 1u;'),
    ('state read in pieces, from the same place', 'runs', 'backend.c', 'v->port.read(v->port.x, fpga, a + i, w, k, err)', 'v->port.read(v->port.x, fpga, a, w, k, err)'),
    ('state written in pieces, in the same place', 'runs', 'backend.c', 'v->port.write(v->port.x, fpga, a + i, w, k, err)', 'v->port.write(v->port.x, fpga, a, w, k, err)'),
    # start
    ('run number that does not change', 'runs', 'run.c', '  v->run++;\n', ''),
    ('one cycle more', 'runs', 'run.c', 'V4_R_N, r->c->N', 'V4_R_N, r->c->N + 1'),
    ('conditions not written', 'runs', 'run.c', 'V4_R_MASK, r->c->mask', 'V4_R_MASK, 0'),
    ('held not written', 'runs', 'run.c', 'V4_R_HELD, r->c->held != 0', 'V4_R_HELD, 0'),
    # inputs and credits
    ('inputs without credits', 'runs', 'run.c', 'if (v->flying[batch] >= v->p.Q) return 0;', ''),
    ('inputs of the cycle after', 'runs', 'run.c', '(uint32_t)(r->c->j0 + r->asked - 1)', '(uint32_t)(r->c->j0 + r->asked)'),
    ('high half of the inputs', 'runs', 'run.c', '>> 16 * (b->e[i].word % 2));', '>> 0);'),
    ('a refused batch is lost', 'runs', 'run.c', 'if (gone) {', 'if (1) {'),
    ('reactive bench asked early', 'runs', 'run.c', '(r->c->reactive && r->asked > r->delivered)', '0'),
    ('inputs too far ahead', 'runs', 'run.c', '|| r->asked >= r->delivered + GROUPS', ''),
    ('credits never taken', 'runs', 'run.c', 'v->flying[lot]--;', ''),
    ('credit that nobody spent', 'runs', 'run.c', ' || !v->flying[lot])', ')'),
    # outputs
    ('credit of the outputs not given back', 'runs', 'run.c', 'return *has == 1 ? give_back(v, m->lot) : 0;', 'return 0;'),
    ('credit of the far outputs not given back', 'runs', 'run.c', 'TRY(give_back(v, v->to_host[i]));', ''),
    ('credit of the far outputs given back at once', 'runs', 'run.c', '*has = c < r->delivered + AHEAD ? 1 : 2;', '*has = 1;'),
    ('low half of the outputs', 'runs', 'run.c', '(uint32_t)m->d[i] << 16 * (b->e[i].word % 2)', '(uint32_t)m->d[i]'),
    ('outputs not emptied', 'runs', 'run.c', 'memset(s->val, 0, 4 * v->p.out.words32);', ''),
    ('outputs before their inputs are asked', 'runs', 'run.c', 'if (!r->c->held && r->asked <= r->delivered) break;', ''),
    ('word of the conditions ignored', 'runs', 'run.c', 'if (s->word & r->c->mask) r->end = c + 1;', ''),
    ('word of the conditions without the mask', 'runs', 'run.c', 'if (s->word & r->c->mask) r->end', 'if (s->word) r->end'),
    ('batch not in the program', 'runs', 'run.c', '!b || b->to != V4_HOST || b->from != f || m->lines != b->rows', '0'),
    ('number of rows', 'runs', 'run.c', ' || m->lines != b->rows)', ')'),
    ('batch of an old run', 'runs', 'run.c', 'if (m->run != v->run)', 'if (0)'),
    ('batch that arrives twice', 'runs', 'run.c', 'if (*has) return v4_fail', 'if (0) return v4_fail'),
    ('batch of a far cycle', 'runs', 'run.c', 'if (c >= r->end || c >= r->delivered + AHEAD + (uint64_t)p->Q)', 'if (0)'),
    # end, errors, between two programs
    ('error bits not read', 'runs', 'run.c', 'if (!e) continue;', 'continue;'),
    ('errors of the port not asked', 'runs', 'run.c', 'return v->port.check(v->port.x, v->err);', 'return 0;'),
    ('it waits forever', 'runs', 'run.c', 'else if (r->polled - r->moved > v->o.wait_ns) return too_long(r);', ''),
    ('it does not wait for the stop', 'runs', 'run.c', 'if (r->stopped && r->delivered == r->end) return 0;', 'if (r->delivered == r->end) return 0;'),
    ('the machine believed clean after an error', 'runs', 'run.c', 'if (e) v->clean = 0;\n  else v->j', 'if (!e) v->j'),
    ('no wait before another program', 'runs', 'backend.c', 'if (v->clean && v4_drain(v)) v->clean = 0;\n  forget(v);', 'forget(v);'),
    ('no wait before loading', 'runs', 'backend.c', 'if (v->clean && v4_drain(v)) v->clean = 0;\n  for (int', 'for (int'),
    ('it does not look at the departures', 'runs', 'run.c', 'if (n) return *nothing = 0;', ''),
]
# Not in the list, because nobody could see them:
# - run.c, a run from another cycle than the one of the machine is refused: the core of the host program never asks for it;
# - run.c, the inputs of a cycle after the stop are not sent: the machine would throw them away and give the credit back, only slower;
# - run.c, an FPGA that goes on after the word that stops the run (`r->arrived > r->end`, `done > r->end`): without one of the two checks, or
#   without both, the run ends with an error all the same, the one of the time; only later and with a poorer text.


def one(fault):
    name, test, file, old, new = fault
    d = os.path.join(WORK, name.replace(' ', '_'), 'host-v4')
    shutil.rmtree(os.path.dirname(d), ignore_errors=True)
    for part in ('src', 'include', 'tests'):
        shutil.copytree(os.path.join(HOST, part), os.path.join(d, part), ignore=shutil.ignore_patterns('__pycache__'))
    os.symlink(os.path.join(os.path.dirname(HOST), 'runtime-host'), os.path.join(os.path.dirname(d), 'runtime-host'))
    shutil.copy(os.path.join(HOST, 'Makefile'), d)
    path = os.path.join(d, 'src', file)
    with open(path) as f:
        text = f.read()
    if text.count(old) != 1:
        return name, test, False, f'the text to change is there {text.count(old)} times'
    with open(path, 'w') as f:
        f.write(text.replace(old, new))
    r = subprocess.run(['make', '-s', 'build/tests.so', 'CFLAGS=-std=c11 -O2 -fPIC'], cwd=d, capture_output=True, text=True)
    if r.returncode:
        return name, test, False, 'it does not compile: ' + r.stderr[-300:]
    env = dict(os.environ, FNXRT_LIB=os.path.join(d, 'build', 'tests.so'), HOST_V4_BUILD=os.path.dirname(d), PYTHONDONTWRITEBYTECODE='1')
    p = subprocess.Popen([sys.executable, os.path.join(HERE, TESTS[test][0]), *TESTS[test][1:]], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=300)
        code = p.returncode
        why = [x for x in out.splitlines() if 'DIFFERENT' in x or 'Error' in x or 'WRONG' in x]
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)                            # it and its own processes
        p.wait()
        code, why = 1, ['it never ends']
    shutil.rmtree(os.path.dirname(d))
    return name, test, code != 0, (why or [f'code {code}'])[0][:150]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--only', nargs='*', default=[])
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    todo = [x for x in FAULTS if not a.only or any(t in x[0] or t == x[1] for t in a.only)]
    missed = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for name, test, seen, why in pool.map(one, todo):
            missed += not seen
            print(f'{"seen  " if seen else "MISSED"} {test:7} {name}: {why}', flush=True)
    print(f'{len(todo) - missed} of {len(todo)} seen')
    print('WRONG' if missed or not todo else 'RIGHT')
    return bool(missed or not todo)


if __name__ == '__main__':
    sys.exit(main())
