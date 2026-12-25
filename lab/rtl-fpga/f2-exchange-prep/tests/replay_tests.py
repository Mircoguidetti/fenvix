#!/usr/bin/env python3
"""The jobs of the group `replay` of run_tests.py; each one is a program of its own.
   replay_tests.py far                             the position in the rings goes over 16 bits: 200 rounds
   replay_tests.py stuck                           the tool that holds the bits at 0 (stuck.py --check)
   replay_tests.py sizes                           the programs of circuit_faults.py reach the sizes of the big circuits and of the contract
   replay_tests.py matrix <kind> <seed> <fpgas>       every FPGA in turn is the simulated one, 5 rounds over the turn of the run number
   replay_tests.py long <seed> <fpgas> <rounds>       many rounds in a row, exchange never turned off; prints cycles and memory
   replay_tests.py faults <seed> <fpgas>              every fault is seen, and the next round after a new start is right
   replay_tests.py broken <seed> <fpgas> <which>      the real circuit broken in one way (0: not broken) is seen; the right one is never stopped
   replay_tests.py halfway <seed> <fpgas>             turned off, or killed, in the middle of a round, and started again
The last line says `ok` or `FAIL`."""
import os
import random
import struct
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import record_replay as rr  # noqa: E402

VCYCLES, TRIALS = 30, 24                   # TRIALS: REPLAY_TRIALS of replay.h
HEADER, LOT, MESSAGE = struct.Struct('<10I'), struct.Struct('<6i'), struct.Struct('<3I')


def need(x, why):
    if not x:
        raise rr.Difference(why)


def right(p, rounds, first):
    n, e = p.many(rounds, first)
    need(n == rounds, f'real {p.real}: {n} rounds of {rounds}, {e}')


def wrong(p, rounds, first, *words):
    """it must fail, with one of these words in the error"""
    n, e = p.many(rounds, first)
    need(n < rounds, f'real {p.real}: a fault went by unseen')
    need(any(w in e for w in words), f'real {p.real}: another error, {e}')
    return e


def sizes(folder):
    """the programs of circuit_faults.py are big enough"""
    import circuit_faults
    need(not circuit_faults.sizes(), 'the recorded programs are too small')
    return 'the recorded programs reach the sizes wanted'


def stuck(folder):
    """stuck.py finds the cuts that the reviews had found by hand"""
    import stuck as tool
    need(not tool.check(), 'stuck.py --check')
    return 'the bits held at 0: known cuts, widths, lists'


def far(folder):
    """a fault that only many rounds show, because the position in the rings goes on from round to round; the right circuit goes as far"""
    import circuit_faults
    name = 'ours, 16 bits of the position in the ring'
    rr.BROKEN[name] = circuit_faults.all_faults()[name]
    rec, out = rr.Recorded(folder, 'long', 0, 2, VCYCLES), []
    for broken in (name, None):
        p = rr.Replay(rec, 0, 1, every=200, broken=broken)
        out.append(p.many(200, 1)[0])
        p.stop() if out[-1] == 200 else None
    need(TRIALS < out[0] < 200 and out[1] == 200, f'rounds: {out}')
    return f'16 bits of the position: stopped at round {out[0]}; the right circuit goes on for {out[1]}'


def matrix(folder, kind, seed, n):
    rec = rr.Recorded(folder, kind, int(seed), int(n), VCYCLES)
    out, rereads = [], 0
    for real in rec.busy:
        p = rr.Replay(rec, real, int(seed) + real)
        right(p, 5, 65533)
        need(p.count('sent') + p.count('lots') > 0, f'real {real}: nothing was exchanged')
        out.append(p.count('cycles'))
        rereads += p.count('rereads')
        p.stop()
    return f'{kind} {seed}, {rec.n} FPGAs, {rec.done} Vcycles, {p.count("messages")} lots in {p.count("bytes")} bytes; {sum(out)} cycles, {rereads} rereads'


def long(folder, seed, n, rounds):
    rec = rr.Recorded(folder, 'dense', int(seed), int(n), VCYCLES)
    p = rr.Replay(rec, int(seed) % rec.n, 1)
    right(p, int(rounds), 65536 - int(rounds) // 2)
    text = (f'{rounds} rounds in a row of {rec.done} Vcycles, {rec.n} FPGAs: {int(rounds) * rec.done} Vcycles, {p.count("cycles")} clock cycles, '
            f'{p.count("lots")} lots checked and {p.count("sent")} sent, {p.count("rereads")} rereads; recording of {p.count("bytes")} bytes in memory')
    p.stop()
    return text


def flipped(rec, folder, real, from_real, r):
    """a copy of the recording with one bit changed in a lot sent by the real one; or in a lot for it of the last Vcycle, which is still in the
    mailboxes that are compared at the end (in one of the Vcycles before, a bit that the program does not use goes by, and rightly)"""
    b = bytearray(open(rec.path, 'rb').read())
    h = HEADER.unpack_from(b)
    lots = [LOT.unpack_from(b, HEADER.size + i * LOT.size) for i in range(h[4])]
    at = HEADER.size + h[4] * LOT.size
    ms = [MESSAGE.unpack_from(b, at + i * MESSAGE.size) for i in range(h[6])]
    ms = [m for m in ms if lots[m[0]][1 if from_real else 2] == real and lots[m[0]][0] == 0]
    if not from_real:
        ms = [m for m in ms if m[1] == max(x[1] for x in ms)]
    if not ms:
        return None
    m = r.choice(ms)
    where = at + h[6] * MESSAGE.size + 2 * (m[2] + r.randrange(lots[m[0]][5]))
    b[where] ^= 1 << r.randrange(8)
    path = os.path.join(folder, 'flipped.fnxr')
    open(path, 'wb').write(b)
    return path


def faults(folder, seed, n):
    seed, n = int(seed), int(n)
    rec = rr.Recorded(folder, 'dense', seed, n, VCYCLES)
    r = random.Random(seed)
    seen = []
    real = seed % rec.n
    fake = (real + 1) % rec.n
    talks = {}                                 # which fakes send lots to the real one: a fault in a message needs a message
    for kind, name in ((1, 'wrong CRC'), (2, 'old session'), (3, 'bell before the lot')):
        p = rr.Replay(rec, real, seed)
        for f in ([talks['fake']] if talks else [x for x in range(rec.n) if x != real]):
            p.how('fault', kind, f, 1, 60)     # put right after a while: everything arrives
            n0 = p.count('faults')
            right(p, 3, 10)
            if p.count('faults') > n0:
                talks['fake'] = fake = f
                break
        need(talks, 'no fake sends anything to the real one: take another seed')
        p.how('fault', kind, fake, 1, 0)       # never put right
        e = wrong(p, 3, 20, 'nothing moves')
        need('round 1 ' in e, f'{name}: {e}')
        p.stop(); p.start()                    # rule 9
        right(p, 2, 30)
        p.stop()
        seen.append(name)
    p = rr.Replay(rec, real, seed)
    p.how('fault', 4, fake, 1, 0)
    wrong(p, 4, 1, 'nothing moves', 'a credit has not come back')
    p.stop(); p.start()
    right(p, 2, 30)
    seen.append('lost credit')
    p.how('slow', fake, 0, 400)
    right(p, 3, 40)
    p.how('slow', fake, 0, 0)
    seen.append('slow fake FPGA (it only takes longer)')
    p.how('run', 0, 0, 1)
    wrong(p, 1, 50, 'nothing moves', 'run')
    p.how('run', 0, 0, 0)
    p.stop(); p.start()
    seen.append('another run number')
    p.how('no loading', 0, 0, 1)               # the machine still has the state of the round before
    wrong(p, 3, 60, 'round 1')
    p.stop()
    seen.append('not loaded again')
    for from_real, words in ((True, ('the recording has',)), (False, ('the recording has', 'state at', 'stopped at', 'nothing moves', 'not in the recording'))):
        found = 0
        for _ in range(4):
            path = flipped(rec, folder, real, from_real, r)
            need(path, 'no lot to change: take another seed')
            good, rec.path = rec.path, path
            q = rr.Replay(rec, real, seed)
            rec.path = good
            rounds, e = q.many(1, 1)
            need(rounds == 1 or any(w in e for w in words), f'one bit changed: another error, {e}')
            found += rounds == 0
            q.stop()
        need(found == 4, f'one bit changed ({"sent" if from_real else "received"}): seen {found} times of 4')
        seen.append(f'one bit changed in a lot {"sent" if from_real else "received"}')
    return f'{rec.n} FPGAs: ' + ', '.join(seen)


UNSEEN = {'does not look at the room in the ring': 'the lots in flight take 24 lines at most, the ring has 2048',
          'the credit before the lot is used': 'the place is read long before the next copy can come'}


def broken(folder, seed, n, which):
    """The real circuit broken in one way of record_replay.BROKEN (0: as it is), replayed as a user would (REPLAY_TRIALS rounds, nobody slow), every FPGA in
    turn the real one: says how many times it is seen, and at least once it must be. The program matters: 32 3 is stopped by its stop lot after 2 Vcycles,
    too few for the credits; the others never stop by themselves; `early 2`, `long 2`, `pauses 2`, `many 8` are those of programs.py"""
    rec = rr.Recorded(folder, seed if seed in rr.programs.OURS else 'dense', 0 if seed in rr.programs.OURS else int(seed), int(n), VCYCLES)
    seed = 0 if seed in rr.programs.OURS else int(seed)
    name = (None, *rr.BROKEN)[int(which)]
    seen, tried, why = 0, [(real, every) for real in rec.busy for every in (1, 200)], ''
    for real, every in tried:
        p = rr.Replay(rec, real, seed, every=every, broken=name)
        rounds, e = p.many(TRIALS, 1)
        seen += rounds < TRIALS
        why = why or e
        need(name or rounds == TRIALS, f'real {real}, every {every}: the right circuit is stopped, {e}')
    need(not name or name in UNSEEN or seen, f'{name}: never seen')
    if name in UNSEEN:
        why = 'the program never gets there: ' + UNSEEN[name]
    return f'{name or "the right circuit"}: seen {seen} of {len(tried)}   {why[:150]}'


def halfway(folder, seed, n):
    rec = rr.Recorded(folder, 'dense', int(seed), int(n), VCYCLES)
    r = random.Random(int(seed))
    real = int(seed) % rec.n
    p = rr.Replay(rec, real, int(seed))
    for i in range(12):
        p.half(7, r.choice([50, 300, 1000, 3000]))
        if i % 2:
            p.crash()                          # nobody turns the real one off; the next program does
        else:
            p.stop()
        p.start()
        right(p, 1, 7)                         # with the number of the run left halfway
    p.stop()
    return f'{rec.n} FPGAs, 6 times turned off and 6 times killed halfway'


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as d:
        try:
            print('ok   ', {'matrix': matrix, 'far': far, 'stuck': stuck, 'sizes': sizes, 'long': long, 'faults': faults, 'broken': broken, 'halfway': halfway}[sys.argv[1]](d, *sys.argv[2:]))
        except rr.Difference as e:
            print('FAIL ', *sys.argv[1:], str(e)[:700])
            sys.exit(1)
