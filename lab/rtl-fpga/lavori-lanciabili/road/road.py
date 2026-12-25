#!/usr/bin/env python3
"""How the 5.5x of a 19.96 kHz Verilator on lr10 can be reached: where the cycles go, what each change takes away, how they add up.
Everything but the inputs is ESTIMATED. Second way, written apart: road.awk; compare_road.sh runs both.  Usage: python3 road.py"""
import csv
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
N = {r['name']: float(r['value']) for r in csv.DictReader(open(HERE / 'road_numbers.csv', encoding='utf-8'))}
NEED = N['goal'] * N['verilator_khz']
MEAN = N['instructions'] / 8 / N['cores']
LOAD = N['load_331'] * 331 / N['cores']                     # heaviest core of lr10 with 324 cores instead of 331
WAIT = N['vcpl_331'] - N['load_331']                        # cycles beyond the heaviest core, 14 stages
# part of WAIT left with 5 stages: whole small chip in one FPGA, the real compiler on eight, and the lane on lr10 itself (another way to cut the same waits)
LEFT = {'low': (N['six_5'] - N['six_load']) / (N['six_14'] - N['six_load']),
        'high': (N['real_5'] - N['real_words_5']) / (N['real_14'] - N['real_words_14']),
        'lane': (N['vcpl_lane'] - N['load_lane']) / WAIT}
FUSE = N['six_load_fused'] / N['six_load']
SEND = [N['last_send'] * N[f'real_send_5_{k}'] / N[f'real_send_14_{k}'] for k in ('best', 'worst')]     # last value sent by lr10 with 5 stages
CLOCKS = (210, 229.9, 250, 275, 300)


def speed(cycles, mhz):
    return mhz * 1000 / cycles / N['verilator_khz']


def compute(left, fuse=1.0, cores=None, press=1.0, receive=None):
    return (LOAD * N['cores'] / (cores or N['cores']) * fuse + WAIT * left) * (receive or N['receive']) * press


def exchange(last, latency, inside, transport, mhz):
    """core cycles from the start to the last value received by the slowest FPGA; the transport is fixed in ns"""
    return last + latency + inside + transport * mhz / 250


def together():
    """the slower of the two accounts; worst: slow computation, late sends, exchange at its limit; best: the opposite; 'as tried' does not
    let the last send leave before the earliest case tried in the circuit. Sends are not made earlier by the richer instructions, and
    received values are needed at once (deadline 0): both can only help"""
    def kinds(low, high, sends, lat, fuse, base=None):
        def work(left, press, receive):
            return base * press * receive if base else compute(left, fuse, press=press, receive=receive)
        slow, fast = work(high, N['press_high'], N['receive_worst']), work(low, N['press_low'], N['receive'])
        for f in CLOCKS:
            tried = (N['send_tested'], N['inside_tested']) if sends[0] < N['send_tested'] else (sends[0], N['inside_low'])
            yield (max(slow, exchange(sends[1], lat, N['inside_high'], N['transport_eight'], f)),
                   max(fast, exchange(tried[0], lat, tried[1], N['transport_eight'], f)),
                   max(fast, exchange(sends[0], lat, N['inside_low'], N['transport_eight'], f)),
                   max(slow, exchange(sends[1], lat, N['inside_high'], N['transport_old'], f)),
                   max(fast, exchange(sends[0], lat, N['inside_high'], N['transport_old'], f)))
    seven = ((N['six_7'] - N['six_load']) / (N['six_14'] - N['six_load']), (N['real_7'] - N['real_words_7']) / (N['real_14'] - N['real_words_14']))
    send7 = [N['last_send'] * N[f'real_send_7_{k}'] / N[f'real_send_14_{k}'] for k in ('best', 'worst')]
    print(f'left of the waits, 7 stages|low {seven[0]:.3f}|high {seven[1]:.3f}|last send {send7[0]:.0f}-{send7[1]:.0f}')
    six = N['vcpl_six_tries']
    lane = [N['last_send'] * N[f'send_lane_{k}'] / N[f'send_plain_{k}'] for k in ('best', 'worst')]     # 24 cores and a lane of 8 on the small chip: the lane weighs more there
    print(f'last send with the lane|{lane[0]:.0f}-{lane[1]:.0f}')
    for name, a in (('14 stages, six attempts', (1, 1, (N['last_send'],) * 2, 14, 1, six)), ('5 stages', (LEFT['low'], LEFT['high'], SEND, 5, 1)),
                    ('7 stages and richer instructions', (*seven, send7, 7, FUSE)), ('5 stages and richer instructions', (LEFT['low'], LEFT['high'], SEND, 5, FUSE)),
                    ('lane', (1, 1, lane, 4, 1, N['vcpl_lane'])), ('lane and richer instructions', (1, 1, lane, 4, 1, N['load_lane'] * FUSE + N['vcpl_lane'] - N['load_lane']))):
        for f, (worst, tried, best, old_worst, old_best) in zip(CLOCKS, kinds(*a)):
            print(f'together|{name}|{f} MHz|worst {speed(worst, f):.2f}|best as tried {speed(tried, f):.2f}|best {speed(best, f):.2f}'
                  f'|older exchange {speed(old_worst, f):.2f}-{speed(old_best, f):.2f}')
    print(f"sends with the richer instructions|{N['send_fused'] / N['send_plain']:.3f} to {N['send_fused_low'] / N['send_plain_low']:.3f} of before")
    for name, last, inside, transport in (('worst', SEND[1], N['inside_high'], N['transport_eight']), ('older exchange, worst', SEND[1], N['inside_high'], N['transport_old']),
                                          ('older exchange, best', SEND[0], N['inside_low'], N['transport_old'])):
        print(f'deadline that brings the exchange to the goal at 250 MHz, 5 stages|{name}|{exchange(last, 5, inside, transport, 250) - 250000 / NEED:.0f}')


def main():
    assert abs(N['vcpl_six_tries'] * 1.268 - N['early_period']) < 2
    print(f'needed|{NEED:.1f} kHz|' + '|'.join(f'{f} MHz: {f * 1000 / NEED:.0f}' for f in CLOCKS))
    with_exchange = N['early_period'] * N['vcpl_one_try'] / N['vcpl_six_tries'] * N['receive']
    free = N['vcpl_one_try'] * N['receive']
    parts = [MEAN, N['fullest_words'] - MEAN, N['vcpl_one_try'] - N['fullest_words'], free - N['vcpl_one_try'], with_exchange - free]
    for name, p in zip(('mean work of a core', 'fullest core over the mean', 'waiting for results', 'receiving', 'exchange not hidden'), parts):
        print(f'today|{name}|{p:.0f}|{100 * p / with_exchange:.0f} %')
    print(f'today|total|{sum(parts):.0f}|{speed(sum(parts), 250):.2f}x at 250 MHz')
    print('left of the waits|' + '|'.join(f'{k} {v:.3f}' for k, v in LEFT.items()) + f'|fused work {FUSE:.3f}')
    rows = {'today, exchange free, one attempt': (free, free),
            'today, exchange free, six attempts': (N['vcpl_six_tries'] * N['receive'],) * 2,
            'A lane, 315 cores': (N['vcpl_lane'] * N['receive'],) * 2,
            'B wait 5': (compute(LEFT['low']), compute(LEFT['high'])),
            'C wait 5, waits as with the lane': (compute(LEFT['lane']),) * 2,
            'D B and richer instructions': (compute(LEFT['low'], FUSE), compute(LEFT['high'], FUSE)),
            'E D, price of early sends': (compute(LEFT['low'], FUSE, press=N['press_low']), compute(LEFT['high'], FUSE, press=N['press_high'])),
            'F E with 354 cores': (compute(LEFT['low'], FUSE, N['most_cores'], N['press_low']), compute(LEFT['high'], FUSE, N['most_cores'], N['press_high'])),
            'only richer instructions, 14 stages': (compute(1, FUSE),) * 2}
    for name, (a, b) in rows.items():
        print(f'compute|{name}|{a:.0f}|{b:.0f}|' + '|'.join(f'{speed(b, f):.2f}-{speed(a, f):.2f}' for f in CLOCKS) + f'|MHz needed {a * NEED / 1000:.0f}-{b * NEED / 1000:.0f}')
    for name, inside, transport in (('one-FPGA delays, inside as run', N['inside_low'], N['transport_one']), ('eight, inside as run', N['inside_low'], N['transport_eight']),
                                    ('eight, inside at its limit', N['inside_high'], N['transport_eight'])):
        for last, lat in ((SEND[0], 5), (SEND[1], 5), (N['last_send'], 14)):
            print(f'exchange|{name}|last send {last:.0f}|' + '|'.join(f'{speed(exchange(last, lat, inside, transport, f), f):.2f}' for f in CLOCKS)
                  + f'|last send allowed at 250: {250000 / NEED - lat - inside - transport:.0f}')
    # what the first test must give: longest period printed by the compiler (no received words, no new instructions) that still reaches the goal
    save = LOAD * (1 - FUSE)
    for f in (229.9, 250):
        limit, trip = f * 1000 / NEED / N['receive'], f / 250
        a, b, c = (f * 1000 / NEED - 5 - inside - way * trip for inside, way in ((N['inside_low'], N['transport_eight']), (N['inside_high'], N['transport_eight']), (N['inside_high'], N['transport_old'])))
        print(f'first test|{f} MHz|cycle at most {limit:.0f}; with the richer instructions {limit + save:.0f}|last send at most {a:.0f}, inside at its limit {b:.0f}, older exchange {c:.0f}')
    print(f"first test|expected cycle with 5 stages|{LOAD + WAIT * LEFT['low']:.0f} to {LOAD + WAIT * LEFT['high']:.0f}")
    print(f"waits over the heaviest core|lr10 {WAIT / N['load_331']:.2f}|small chip, eight FPGAs {(N['real_14'] - N['real_words_14']) / N['real_words_14']:.2f}|small chip, one FPGA {(N['six_14'] - N['six_load']) / N['six_load']:.2f}")
    together()
    # larger chips: x times lr10, same boxes, computation only. Exponent .61: Parendi, 17.86 kHz with 33 cores and 9.27 with 97. Work and program grow with the chip, waits and exchange do not
    big = N['program'] / N['fullest_words']
    print(f'bigger|largest that fits by program|{big:.2f} x lr10|with fused {big / FUSE:.2f}')
    for x in (1.5, big):
        for name, left, fuse in (('today', 1, 1), ('B', LEFT['lane'], 1), ('D', LEFT['lane'], FUSE)):
            ours = (LOAD * fuse * x + WAIT * left) / (LOAD * fuse + WAIT * left)
            print(f'bigger|{x:.2f} x lr10|{name}|we slow {ours:.2f}|Verilator {x ** .61:.2f} to {x:.2f}|our ratio changes by {x ** .61 / ours:.2f} to {x / ours:.2f}')


if __name__ == '__main__':
    main()
