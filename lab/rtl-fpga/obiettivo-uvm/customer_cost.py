#!/usr/bin/env python3
"""What one waited UVM test costs a customer today and with us, and the speed we need. ESTIMATES on the inputs of customer_inputs.txt.
Cost of a test = machine and license time + a quarter of the working hours (9-17, Monday-Friday) from launch to result. One compilation
per run (RUNS). With a paid simulator its license stays on while we run (Plan B). "Average" = 40 launches, every hour 9-16, Monday-Friday.
RULE for "it is worth buying": launched at 9 it saves at least a third, and on the average launch it does not cost more.
Second way: customer_cost.awk."""
import os
v = {}
for line in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'customer_inputs.txt')):
    c = line.split('#')[0].split()
    if c:
        v[c[0]] = float(c[1])
CORE = v['CPU'] / v['CORES']
TODAY = {'Verilator': (v['CPU'], 0, v['VER']), 'paid, low license': (CORE, v['LOW'], v['PAID']),
         'paid, high license': (CORE, v['HIGH'], v['PAID'])}
BOARDS = {'8 FPGAs': v['F2'] + v['PRICE'], '1 FPGA': v['F1'] + v['PRICE1']}
NINE, ALL = [9], [24 * d + h for d in range(5) for h in range(9, 17)]


def worked(t):
    week, r = divmod(t, 168)
    day, h = divmod(r, 24)
    return week * 40 + min(day, 5) * 8 + (min(max(h - 9, 0), 8) if day < 5 else 0)


def cost(starts, build, run, rate):
    b = build / 3600 / v['RUNS']
    return b * v['CPU'] + run * rate + v['WAIT'] * v['ENG'] * sum(worked(s + b + run) - worked(s) for s in starts) / len(starts)


def pair(starts, hours, today, board, speed):
    rate, lic, build = TODAY[today]
    return cost(starts, build, hours, rate + lic), cost(starts, v['US'], hours / speed, BOARDS[board] + lic)


def need(starts, hours, today, board, share):
    lo, hi = 1, 1e4
    for _ in range(60):
        m = (lo + hi) / 2
        old, new = pair(starts, hours, today, board, m)
        lo, hi = (m, hi) if new > old * share else (lo, m)
    return hi


def rule(hours, today, board):
    return max(need(NINE, hours, today, board, 2 / 3), need(ALL, hours, today, board, 1))


def show(board, hours, speed):
    for t in TODAY:
        a, b = pair(NINE, hours, t, board, speed), pair(ALL, hours, t, board, speed)
        print(f'{board}, {hours} h, {t}, speed {speed:g}: at 9 {a[0]:.0f} -> {a[1]:.0f} $ ({100 * (1 - a[1] / a[0]):.0f} %), average {b[0]:.0f} -> {b[1]:.0f} $ ({100 * (1 - b[1] / b[0]):.0f} %)')


def choice(hours, today, speed):                                       # the customer keeps the old simulator and uses us only when it costs less
    p = [pair([s], hours, today, '8 FPGAs', speed) for s in ALL]
    old = sum(a for a, _ in p)
    print(f'8 FPGAs, {hours} h, {today}, speed {speed:g}, used only when it costs less: {sum(b < a for a, b in p)} launches of 40, average {old / 40:.0f} -> {sum(map(min, p)) / 40:.0f} $ ({100 * (1 - sum(map(min, p)) / old):.0f} %)')


def bench(k, b, r, us):                                                # against Verilator with the same packets, as in soglie.py
    return (b / r + 1 - b) / (b / r + (1 - b) / k + us / v['TVER'] * (1 - b))


def heaviest(s, k, us):
    lo, hi = 0, 1
    for _ in range(60):
        m = (lo + hi) / 2
        lo, hi = (m, hi) if bench(k, m, 4, us) >= s else (lo, m)
    return 100 * lo


for hours in (8, 4):
    for speed in (2.45, 4, 5.5):
        show('8 FPGAs', hours, speed)
for speed in (2.45, 4):
    show('1 FPGA', 4, speed)
for hours in (4, 8):
    for speed in (2.45, 4, 5.5):
        for t in TODAY:
            choice(hours, t, speed)
for board, hours in (('8 FPGAs', 2), ('8 FPGAs', 4), ('8 FPGAs', 5), ('8 FPGAs', 6), ('8 FPGAs', 7), ('8 FPGAs', 8), ('8 FPGAs', 10), ('8 FPGAs', 24), ('1 FPGA', 4), ('1 FPGA', 8)):
    for t in TODAY:
        print(f'need, {board}, {hours} h, {t}: a third less at 9 {need(NINE, hours, t, board, 2 / 3):.2f}, even on average '
              f'{need(ALL, hours, t, board, 1):.2f}, rule {rule(hours, t, board):.2f}')
for name in ('PRICE 11', 'PRICE 35', 'WAIT 0.1', 'WAIT 0.5', 'LICENSE 14', 'LICENSE 25', 'LICENSE 6.25', 'US 5400', 'ENG 42.34', 'RUNS 3'):
    key, value = name.split()
    saved, old = dict(v), dict(TODAY)
    if key == 'LICENSE':
        TODAY['paid, high license'] = (CORE, float(value), v['PAID'])
    else:
        v[key] = float(value)
    BOARDS['8 FPGAs'] = v['F2'] + v['PRICE']
    t = 'paid, high license' if key == 'LICENSE' else 'Verilator'
    print(f'{name}, 8 FPGAs, 8 h, {t}: rule {rule(8, t, "8 FPGAs"):.2f}')
    v.update(saved); TODAY.update(old); BOARDS['8 FPGAs'] = v['F2'] + v['PRICE']
for t in TODAY:
    rate, lic, _ = TODAY[t]
    a = [cost(NINE, v['BLOCK'], 1 / 6, rate + lic)] + [cost(NINE, v['SMALL'], 1 / 6 / k, BOARDS['1 FPGA'] + lic) for k in (2.45, 4)]
    k = 1
    while cost(NINE, v['SMALL'], 1 / 6 / k, BOARDS['1 FPGA'] + lic) > a[0] * 2 / 3:
        k += .001
    print(f'small block, 1 FPGA, 10 minute test, {t}: today {a[0]:.2f} $, at speed 2.45 {a[1]:.2f} $, at speed 4 {a[2]:.2f} $; a third less from {k:.2f}')
print(f'waiting for the small block: today {10 + v["BLOCK"] / 60:.1f} minutes, at speed 4 {2.5 + v["SMALL"] / 60:.1f}')
for lic, name in ((v['LOW'], 'low'), (v['HIGH'], 'high')):
    r, new = CORE + lic, (BOARDS['8 FPGAs'] + lic) / 4
    print(f'8 h test at night, {name} license: today {8 * r:.1f} $, at speed 4 {8 * new:.1f} $; 100 licenses on all year {100 * 8760 * r / 1e6:.2f} M$')
print(f'8 h test at night, Verilator: today {8 * v["CPU"]:.1f} $, at speed 4 {2 * BOARDS["8 FPGAs"]:.1f} $')
for k in (5.5, 7.8, 10.5):
    print(f'engine {k:g}, packets 4 times: bench 20 % gives {bench(k, .2, 4, 2.5):.2f}-{bench(k, .2, 4, 0):.2f}, 50 % gives {bench(k, .5, 4, 2.5):.2f}-{bench(k, .5, 4, 0):.2f}; '
          f'4 is reached up to a bench of {heaviest(4, k, 2.5):.0f}-{heaviest(4, k, 0):.0f} %')
x = [.5 / (((1 - .5) * (1 - 4 / 5.5) - 4 * us / v['TVER'] * .5) / 3) for us in (0, 2.5)]
print(f'engine 5.5, bench 50 %: 4 needs packets {x[0]:.1f}-{x[1]:.1f} times')
v['F2'] = 19.80
BOARDS['8 FPGAs'] = v['F2'] + v['PRICE']
print(f'F2 in Frankfurt, 8 FPGAs, 8 h, Verilator: rule {rule(8, "Verilator", "8 FPGAs"):.2f}')
for name, cycles in (('without lane', 3889), ('with lane', 1851)):    # 6-core Rocket on 1 FPGA at 250 MHz (RIMISURA.md) against parendi_tab3.csv, row lr3
    k = [250000 / cycles / verilator for verilator in (60.93, 33.89)]
    text = [f'{100 * b:.0f} % {min(seen):.2f}-{max(seen):.2f}' for b in (.2, .5)
            for seen in [[(b / 4 + 1 - b) / (b / 4 + (1 - b) / e + us * ver / 1000 * (1 - b)) for e, ver in zip(k, (60.93, 33.89)) for us in (0, 2.5)]]]
    print(f'medium chip, {name}: engine alone {k[0]:.2f}-{k[1]:.2f}, with a bench of ' + ', '.join(text))
