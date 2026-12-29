"""The faults of which we say that nobody can see them, or that only the times change: the reason, read in the circuit, and stimuli made on purpose to prove it wrong.

Each stimulus runs on the right circuit and on the broken one, with the same times. Everything that comes out of the FPGA (bus, registers, host port, state) goes in a trace, cycle by
cycle. The reason is wrong if a stimulus sees something; `nothing` is wrong also if one trace is different. Where only the times change, at least one trace must be different: a fault
that never moves anything has not been put to the test.

Usage: refute.py [words of the fault or of the stimulus] [--seeds 2] [--processes 3] [--out results.jsonl]; check.py makes the table from what is written there"""
import argparse
import concurrent.futures
import json
import random
import time

import board as B
import drills
import shape
from board import HOST, REG
from drills import C4, Z, Prog, QUIET, Seen, drill, expect, lots_for_itself, machine, many_starts, out_of, wait_stop

# fault: (class, reason). The class `nothing`: every output the same in every cycle; `times`: the values and their order are the same; `mute`: a register tells something false, for so
# short a time that nobody on a real board can find out
REASONS = {
    'exchange, `idle` with lines queued for itself': ('mute',
        'The status says that there is nothing left, and there is. A line for itself waits in the short queue only as long as the machine does not take it: one cycle with one clock, and in that cycle the sender still says that it has seen it go by. '
        'With slower cores up to 16 lines may wait, a few tens of cycles, and the status says 1 that much earlier. Whoever has read it can turn off only when the answer has come back and '
        'the command has gone, and by then the lines are in the queue of the crossing: nothing is lost, and no other register tells the difference.'),
    'exchange, `stopped` with writes halfway': ('nothing',
        'After off no new address leaves. An address already up goes into the empty register slice of exchange_shell in one cycle, and from then on it counts as `outstanding` until its '
        'confirmation: `stopped` can be wrong for the first cycle after off, when no access can read it.'),
    'exchange, lines to the machine while off': ('times',
        'Without that line the output register of the exchange is emptied one cycle later, by its own rules, because the queues before it are already empty: it is as if off had come '
        'one cycle later.'),
    'core, consegna: ferma non guarda i registri verso i core': ('times',
        'The machine may stop at most DT = 2 cycles before the last write in the mailboxes. In those cycles the registers of the writes go on by themselves, the state lots have already '
        'been counted (`attesi`), and the first command of the host can come only later. True up to DT = 2.'),
    'core, raccolta: vuota con un passo in viaggio': ('nothing',
        'When the drain is over, a step still under way has always another one in each of the cycles before it (the collection was behind, and then it makes one step per cycle): one of '
        'the two registers after the pipeline (a_v, b_v) is always full, and `vuota` stays at 0. True for DT = 2: the pipeline has 2 x DT = 4 places and the drain waits DP + L + 4.'),
    'core, host: fermo un ciclo prima dei core': ('times',
        'The state says 0 one cycle early. Whoever reads it can give a command only when the answer has come back, at least 3 cycles later: by then the cores have stopped.'),
    'core, apertura prima del tempo': ('times',
        'The lots of the next Vcycle are let in DP cycles early, but between the opening and the first write in a mailbox there are 7 cycles and more; the last read of the Vcycle before '
        'was issued at least L cycles before its end. The place is already free.'),
    'core, consegna: decide coi confronti di prima (j)': ('times',
        'The lot looked at in the very cycle in which j changes is judged with the old j: at worst it is left waiting. It is looked at again at the next change of j or of the state, and '
        'its values are needed only after that (a state lot k in Vcycle k + 1, an input k in Vcycle k, opened at k - 1).'),
    'core, consegna: decide coi confronti di prima (j, ingressi)': ('times',
        'As the one before, only for the lots that are not of state: an input for Vcycle k, or its stop word, opens when j is k - 1, and at worst it is looked at again when j becomes k.'),
}
SHORT = tuple(f for f in REASONS if f.startswith('core, '))
# these have a drill too, that measures the time (drills.py); here the reason why the values cannot change, and the programs that look at them
TIMED = {
    'core, consegna: apre gli ingressi un periodo dopo': 'An input for Vcycle k goes in when j is k, and not when it is k - 1. The agenda does not let the core that reads it go on before it has gone in: the core waits longer.',
    'exchange, bells repeated every 256 cycles and not 512': 'A repeated bell says the same positions as the one before, and who reads it takes only a position further on: it is only a write more.',
    'exchange, cadence of register 7 ignored': 'The cadence says only how often the bells are looked at: a new one is seen earlier or later.',
    'exchange, wait of register 7 ignored': 'The wait says only how long a credit looks for a message to travel with: it leaves earlier or later, always once.',
    'exchange, `head` given back at half a ring and not at a quarter': 'The room of the ring is given back later: who writes thinks that there is less than there is, and waits. It never thinks that there is more.',
    'exchange, `head` given back only with the repetition': 'As the one before: the room is known with the next repeated bell for that participant: one leaves every 512 cycles, a participant at a time.',
}
REASONS.update({f: ('times', x) for f, x in TIMED.items()})
STIMULI = {}


def stimulus(against, F=2, extra=False):
    """against: the faults it puts to the test; extra: it returns what it has seen, and refute compares it too"""
    def keep(f):
        drill((), 'any shape', '', F=F)(f)
        f.against = [against] if isinstance(against, str) else list(against)
        STIMULI[f.__name__] = f
        return f
    return keep


# ---------------------------------------------------------------------- short periods, one after the other: every phase between arrivals, periods and stops
def short(name, vcycles, against=SHORT, runs=3, **k):
    def one(t):
        prog = Prog(**k)
        pl = t.play(prog, mask=int(prog.stop > 0))
        pl.load(t.run)
        for i in range(runs):
            pl.start(t.run if i == 0 else t.next_run(), vcycles // runs, ask=1 << 20 if prog.stop else None)
            pl.play()
            wait_stop(pl)
        pl.finish()
    one.__name__ = f'short_{name}'
    stimulus(against, F=k.get('F', 3))(one)


short('three', 900)
short('stop_word', 512, runs=8, stop=64, Q=3)
short('two_deep', 900, F=2, words=5, inputs=5, outs=3, Q=4)
short('last_read', 900, F=2, words=4, inputs=4, outs=2, Q=4, last_read=True)
short('last_read_three', 600, words=9, inputs=9, outs=9, Q=3, last_read=True)
short('wide', 150, F=2, words=360, inputs=360, outs=36, Q=3)
short('outputs', 300, F=2, state=False, words=200, inputs=2, outs=200, Q=4)

short('all_lots', 300, against=TIMED, words=9, inputs=9, outs=9, Q=2)
short('all_lots_four_deep', 300, against=TIMED, F=2, words=200, inputs=200, outs=200, Q=4)
short('full_rings', 60, against=TIMED, F=2, state=False, words=1184, inputs=1184, outs=1184, outputs=4, Q=4)


@stimulus([f for f in TIMED if 'register 7' in f])
def every_cadence_and_wait(t):
    """register 7 with other numbers for each run: from bells looked at without a pause to one every 700 cycles, from credits that never wait to 3,000 cycles"""
    pl = t.play(Prog(F=2, words=9, inputs=9, outs=9, Q=2))
    pl.load(t.run)
    for i, (cadence, wait) in enumerate(((1, 1), (700, 64), (48, 3000), (1, 3000), (700, 1), (100, 300))):
        pl.b.set_reg(B.CADENCE, cadence | wait << 16)
        pl.start(t.run if i == 0 else t.next_run(), 30)
        pl.play()
        wait_stop(pl)
        pl.finish()


@stimulus([f for f in TIMED if 'given back' in f])
def rings_full_of_inputs(t):
    """nothing leaves but credits, and they wait up to 2,000 cycles: the only bells are those for the ring, of which twelve lots of 11 lines take more than a quarter"""
    pl = t.play(Prog(F=2, state=False, only_in=(0, 1), words=1056, inputs=1056, split=3, Q=4), times=(5, 10, 0, 1, 0, 8, 0))
    pl.b.set_reg(B.CADENCE, 48 | 2000 << 16)
    pl.load(t.run)
    for i in range(3):
        pl.start(t.run if i == 0 else t.next_run(), 25)
        pl.play()
        wait_stop(pl)
    pl.finish()


@stimulus([f for f in SHORT if 'apertura' not in f and 'raccolta' not in f])
def starts_while_old_inputs_arrive(t):
    many_starts(t, Prog(F=2, words=4, inputs=4, outs=2, Q=4), 200, 1, stray=3, spread=150, times=QUIET)


@stimulus([f for f in SHORT if 'apertura' not in f and 'raccolta' not in f])
def starts_while_a_long_input_goes_in(t):
    many_starts(t, Prog(F=2, words=360, inputs=360, outs=4, Q=3), 60, 1, stray=2, spread=300, times=QUIET)


@stimulus('core, raccolta: vuota con un passo in viaggio')
def starts_with_lots_to_collect(t):
    many_starts(t, Prog(F=2, state=False, words=1056, inputs=4, outs=1056), 6, 1)


@stimulus('core, raccolta: vuota con un passo in viaggio')
def collection_behind_at_every_distance(t):
    """the last steps of the collection leave from many cycles before the end of the drain to many cycles after"""
    for words in (40, 200, 504):
        for slack in range(0, 24, 2 if words < 504 else 4):
            pl = t.play(Prog(F=2, state=False, words=words, inputs=2, outs=words, slack=slack), times=QUIET)
            pl.load(t.run)
            pl.start(t.run, 1)
            for _ in range(3):
                drills.hammer(pl, t.next_run(), 1, 1)
            pl.play()
            pl.finish()


@stimulus('core, host: fermo un ciclo prima dei core', F=3)
def write_after_state_0(t):
    """the state is read in every cycle around the end; as soon as it says 0, a write in a core: it must be accepted"""
    pl = t.play(Prog())
    b = pl.b
    drills.bad_program(pl, t.run, 'nothing')
    b.wait(300)
    wait_stop(pl)
    for d in range(30, 130):
        a, v = C4.a_core(t.r.randrange(9), C4.SP_REG, 700 + d), d + 1
        b.put(REG(B.M_ERR), 1)
        b.put(REG(B.M_START), t.next_run())
        b.wait(d)
        while machine(b, B.M_STATE):
            pass
        b.put(a, v)
        got, e = b.get(a) & 0xFFFF, machine(b, B.M_ERR)
        expect(got == v and not e & 1, 'mute', f'the state says 0, and the write that follows is not done: {got} instead of {v}, errors {e:#x}')


# ---------------------------------------------------------------------- the exchange
@stimulus('exchange, `stopped` with writes halfway', F=3)
def off_when_the_repeated_bell_leaves(t):
    """the first repeated bell leaves 512 cycles after turning on. Off in each cycle around it: `stopped`, once said, must stay"""
    pl = t.play(Prog(), times=(50, 100, 0, 1, 0, 8, 0))
    b = pl.b
    b.off()
    b.set_reg(B.CADENCE, 0xFFFF | 64 << 16)
    for d in range(470, 530):
        for late in range(3):
            b.on()
            b.wait(d)
            b.set_reg(B.COMMAND, 0)
            b.wait(late)
            first, second = b.reg(B.STATUS), b.reg(B.STATUS)
            expect(not (first & B.STOPPED and not second & B.STOPPED), 'mute', f'off {d} cycles after on: the status says `stopped` ({first}), and then it does not ({second})')
            b.off()


@stimulus('exchange, `stopped` with writes halfway')
def off_in_the_middle_of_many_lots(t):
    for d in range(20):
        pl = t.play(Prog(F=2, state=False, inputs=0, words=100, outs=100, outputs=16, Q=4), times=(50, 100, 0, 1, 0, [8, 2][d % 2], 0))
        b = pl.b
        pl.load(t.run)
        pl.start(t.run, 4)
        b.wait(150 + 21 * d)
        b.set_reg(B.COMMAND, 0)
        said = False
        for _ in range(60):
            s = b.reg(B.STATUS) & B.STOPPED
            expect(s or not said, 'mute', f'attempt {d + 1}: the status says `stopped`, and then it does not')
            said = said or s
        expect(said, 'stops', 'it never stops')


def many_for_itself(t):
    """8 lots of 16 lines for itself in every Vcycle, among others for the host and inputs"""
    pl = t.play(Prog(F=2, state=False, words=504, inputs=300, outs=504, outputs=10, Q=2))
    pl.load(t.run)
    mine = pl.mine[1:9]
    lots_for_itself(pl, mine, 16)
    pl.start(t.run, 12)
    pl.play()
    pl.b.wait(3000)
    out = [out_of(pl, i) for i in mine]
    expect(not any(out), 'stops', f'credits for lots to itself that are missing: {out}')
    pl.finish()


stimulus('exchange, `idle` with lines queued for itself')(many_for_itself)


@stimulus('exchange, `idle` with lines queued for itself')
def clocks_many_for_itself(t):
    many_for_itself(t)


def off_as_soon_as_idle(t):
    """only one lot leaves, 16 lines, and it is for itself: off as soon as `idle` is read, at every moment. Then on again: nothing must be lost"""
    said = 0
    pl = t.play(Prog(F=2, state=False, words=504, inputs=0, outs=504), times=QUIET)
    b, i = pl.b, pl.mine[0]
    pl.load(t.run)
    lots_for_itself(pl, [i], 16)
    n = 0
    for d in range(120):
        b.put(REG(B.M_N), 1)
        b.put(REG(B.M_START), (t.run + d) & 0xFFFF)
        n += 1
        b.wait(pl.p.V)
        while machine(b, B.M_STATE):                                   # as long as it runs, `idle` promises nothing about the lots to come
            pass
        b.wait(d % 40)
        if b.reg(B.STATUS) & B.IDLE:
            said += 1
            b.set_reg(B.COMMAND, 0)
            b.wait(400)
            b.off()
            b.on()
            for x in pl.party.values():
                x.start()
        b.wait(600)
        got, done, e = out_of(pl, i), machine(b, B.M_DONE), pl.errors()
        expect(got == 0 and done == n and not e, 'mute', f'attempt {d + 1}: the status said that nothing was left, and a lot for itself is lost: {got} copies out, {done} Vcycles, {e}')
    if not 0 < said < 120:
        drills.missed(f'`idle` was read in {said} attempts out of 120: the moment has not been crossed')


stimulus('exchange, `idle` with lines queued for itself')(off_as_soon_as_idle)


@stimulus('exchange, `idle` with lines queued for itself')
def status_in_every_cycle(t):
    """the status read in each cycle around a lot of 16 lines for itself: if it says that nothing is left, the lot has already been taken when the answer comes back"""
    pl = t.play(Prog(F=2, state=False, words=504, inputs=0, outs=504), times=QUIET)
    b, i = pl.b, pl.mine[0]
    pl.load(t.run)
    lots_for_itself(pl, [i], 16)
    b.put(REG(B.M_N), 1)
    for d in range(140):
        b.put(REG(B.M_START), (t.run + d) & 0xFFFF)
        b.wait(pl.p.V + 40 + d)
        b.reg(B.STATUS)
        b.wait(600)
        expect(out_of(pl, i) == 0 and not pl.errors(), 'stops', 'the lot for itself is lost')


@stimulus('exchange, `idle` with lines queued for itself')
def clocks_off_as_soon_as_idle(t):
    off_as_soon_as_idle(t)


@stimulus('exchange, `idle` with lines queued for itself')
def clocks_half_off_as_soon_as_idle(t):
    off_as_soon_as_idle(t)


@stimulus('exchange, `idle` with lines queued for itself')
def clocks_half_status_while_lines_for_itself_wait(t):
    """12 lots of 11 lines for itself come out while three inputs of 62 lines fill the queue towards the cores: the status, read around the moment in which the last one is taken"""
    for d in range(300, 345, 5):
        t.r = random.Random(f'{t.seed} {t.real}')
        pl = t.play(Prog(F=2, state=False, words=352, outs=352, inputs=1980, outputs=12, Q=4), times=(5, 10, 0, 1, 0, 8, 0))
        b, host, i = pl.b, pl.party[HOST], drills.inputs_of(pl)[0]
        pl.load(t.run)
        lots_for_itself(pl, pl.mine, 11)
        b.put(REG(B.M_N), 1)
        host.send(pl.p.lots[i]['at_to'], t.run, 0, pl.p.input(pl.real, 0))
        b.wait(2000)
        b.put(REG(B.M_START), t.run)
        b.wait(1000)
        for z in range(3):                                             # for the next run: they wait in their places
            host.send(pl.p.lots[i]['at_to'], t.run + 1 & 0xFFFF, 1 + z, pl.p.input(pl.real, 0))
        b.wait(d)
        b.reg(B.STATUS)
        b.wait(3000)
        out = [out_of(pl, i) for i in pl.mine]
        expect(not any(out) and not pl.errors(), 'stops', f'credits for lots to itself that are missing: {out}, {pl.errors()}')


@stimulus('exchange, `idle` with lines queued for itself')
def stop_words_for_itself(t):
    """the stop word for itself is the last thing that leaves; run after run"""
    prog = Prog(F=2, state=False, stop=2, myself_last=True, words=2, outs=2)
    pl = t.play(prog, mask=1, times=QUIET)
    pl.load(t.run)
    for i in range(60):
        pl.start(t.run if i == 0 else t.next_run(), 2, ask=1000)
        pl.play()
        pl.finish()


def after_off(t, d, fault):
    """off `d` cycles after an input of 16 lines has left the host (bells and lines take 20 cycles), then on again without a reset of the cores (the contract wants one): what the machine has got"""
    t.fault = fault
    t.r = random.Random(f'{t.seed} {t.real}')                          # the same times every time
    pl = t.play(Prog(F=2, state=False, words=504, inputs=504, outs=504, Q=2), times=(20, 20, 0, 1, 0, 8, 0))
    b, i = pl.b, drills.inputs_of(pl)[0]
    pl.load(t.run)
    b.set_reg(B.CADENCE, 1 | 64 << 16)
    b.wait(100)
    b.put(REG(B.M_N), 1)
    b.put(REG(B.M_START), t.run)
    pl.party[HOST].send(pl.p.lots[i]['at_to'], t.run, 0, pl.p.input(pl.real, 0))
    b.wait(d)
    b.set_reg(B.COMMAND, 0)
    b.wait(600)
    b.off()
    b.on()
    b.wait(1500)
    registers = b.dump([C4.a_core(q % 9, C4.SP_REG, 20 + q // 9) for q in range(504)])
    return [machine(b, n) for n in (B.M_STATE, B.M_ERR, B.M_T, B.M_J, B.M_DONE)] + [b.reg(B.ERRORS)] + registers


@stimulus('exchange, lines to the machine while off')
def off_while_an_input_arrives(t):
    """in each cycle: what the machine has got is what it would have got with off in that cycle, or one cycle later"""
    fault, low, high = t.fault, 0, 400
    nothing = after_off(t, low, None)
    expect(after_off(t, high, None) != nothing, 'stops', 'the lot never arrives')
    while high - low > 1:                                              # the first cycle in which the lot has arrived
        d = (low + high) // 2
        low, high = (d, high) if after_off(t, d, None) == nothing else (low, d)
    around = range(high - 6, high + 5)
    right = [after_off(t, d, None) for d in around]
    for z, d in enumerate(around[:-1]):
        expect(after_off(t, d, fault) in right[z:z + 2], 'silent', f'off after {d} cycles: the machine has got something else')
    t.fault = fault


@stimulus('exchange, lines to the machine while off')
def clocks_off_while_an_input_arrives(t):
    off_while_an_input_arrives(t)


@stimulus('exchange, `stopped` with writes halfway')
def clocks_off_in_the_middle_of_many_lots(t):
    off_in_the_middle_of_many_lots(t)


# ---------------------------------------------------------------------- the runs
def one(job):
    fault, name, real, seed, run = job
    begin, out = time.time(), []
    for f in (None, fault):
        seen, t = drills.run(name, fault=f, real=real, seed=seed, run=run, trace=True)
        out.append((seen and f'{seen.kind}: {seen.text}', t.traces + [t.b.trace()], t.b.cycle, t.b.referee()))
    (r, a, _, ref), (f, b, cycles, _) = out
    return dict(fault=fault, stimulus=name, real=real, seed=seed, run=run, right=r or (f'referee: {ref[1]}' if ref[0] else None), seen=f, same=a == b, cycles=cycles, programs=t.programs, version=drills.version(), seconds=round(time.time() - begin, 1))


def jobs(words=(), seeds=2):
    for fault in REASONS:
        for name, s in STIMULI.items():
            if fault in s.against and (not words or any(w in fault or w in name for w in words)):
                for seed in range(1, seeds + 1):
                    yield fault, name, seed % s.F, seed, (65527, 32759)[seed % 2]


AT_LEAST = 3                                                           # seeds of each stimulus for each reason


def verdict(rows):
    """{fault: (class, None or what is wrong)}"""
    out = {}
    for fault, (kind, _) in REASONS.items():
        mine = [x for x in rows if x['fault'] == fault]
        bad = next((f'{x["stimulus"]}, seed {x["seed"]}: the right circuit, {x["right"]}' for x in mine if x['right']), None) or \
            next((f'{x["stimulus"]}, seed {x["seed"]}: seen, {x["seen"]}' for x in mine if x['seen']), None)
        seeds = {name: {x['seed'] for x in mine if x['stimulus'] == name} for name, s in STIMULI.items() if fault in s.against}
        few = [f'{name} with {len(s)} seeds' for name, s in seeds.items() if len(s) < AT_LEAST]
        if not bad and (few or not seeds):
            bad = f'not put to the test enough ({AT_LEAST} seeds each): {", ".join(few)}'
        elif not bad and kind == 'nothing' and not all(x['same'] for x in mine):
            bad = 'an output is different: ' + next(x['stimulus'] for x in mine if not x['same'])
        elif not bad and kind != 'nothing' and all(x['same'] for x in mine):
            bad = 'no stimulus changes anything: the fault has not been put to the test, or it is `nothing`'
        out[fault] = kind, bad
    return out


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('words', nargs='*')
    p.add_argument('--seeds', type=int, default=2)
    p.add_argument('--processes', type=int, default=3)
    p.add_argument('--out')
    a = p.parse_args()
    rows = []
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        for x in e.map(one, jobs(a.words, a.seeds)):
            rows.append(x)
            print('BAD' if x['right'] or x['seen'] else 'ok ', x['stimulus'], f'[{x["fault"]}]', f'real {x["real"]} seed {x["seed"]}:', x['right'] or x['seen'] or ('the same trace' if x['same'] else 'other times'),
                  f'({x["cycles"]} cycles, {x["seconds"]} s)', flush=True)
    if a.out:
        with open(a.out, 'w', encoding='utf-8') as f:
            f.writelines(json.dumps(x, ensure_ascii=False) + '\n' for x in rows)
    for fault, (kind, bad) in verdict(rows).items():
        if any(x['fault'] == fault for x in rows):
            print(f'{kind:8}', fault, '--', bad or 'the reason holds')
