"""Test 3: the 25 forms of SystemVerilog bench that N5 measured (n5-clock/guscio/misura_t10.py), with the real wrapper: 18 give
the ports of the chip at every instant (5 of them stopped before uvm-memory-write), the 7 others stop, and up to the stop every instant is the same. Then the forms that the
reviews of the plan asked for. Usage: python3 -I prova_forms.py NEW_FOLDER [FORM,...]"""
import concurrent.futures as cf
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402
sys.path.insert(0, os.path.join(K.N5, 'guscio'))
import misura_t10 as T10  # noqa: E402

STOPPED = {'d', 'g', 'g3', 'h', 'h2', 'k', 'm'}
# forms of one or two clocks: (chip file, top, clocks, ports, what the bench does, the word that its stop has or None)
ONE = """  reg clk = 0, rst = {rst}, rst_n = {rst_n}; reg [7:0] d = 0; wire [7:0] q, p, s;
  mix dut(.clk(clk), .rst(rst), .rst_n(rst_n), .d(d), .q(q), .p(p), .s(s));
  watch w(.clk(clk), .rst(rst), .rst_n(rst_n), .d(d), .q(q), .p(p), .s(s));
  always #5 clk = ~clk;
  initial #3000 $finish;
"""
D = '  always @(posedge clk) d <= $urandom;\n'
MORE = {
    'rise_at_0': (ONE.format(rst=0, rst_n=0) + D + '  initial begin rst = 1; #22 rst = 0; rst_n = 1; #400 rst = 1; #4 rst_n = 0; #30 rst = 0; rst_n = 1; end\n', None),
    'rise_nb': (ONE.format(rst=0, rst_n=1) + D + '  initial begin repeat (9) @(posedge clk); rst <= 1; repeat (2) @(posedge clk); rst <= 0; rst_n <= 0; @(posedge clk) rst_n <= 1; end\n', None),
    'rise_eq': (ONE.format(rst=0, rst_n=1) + D + '  initial begin repeat (9) @(posedge clk); rst = 1; end\n', '`=`'),
    'fall_eq': (ONE.format(rst=0, rst_n=1) + D + '  initial begin repeat (9) @(posedge clk); rst_n = 0; end\n', '`=`'),
    'input_eq': (ONE.format(rst=0, rst_n=1) + '  always @(posedge clk) d = d + 3;\n', '`=`'),
    'input_after_0': (ONE.format(rst=0, rst_n=1) + '  always @(posedge clk) begin #0 d = d + 3; end\n', '`=`'),
    'pulse': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #201 rst = 1; #1 rst = 0; end\n', 'twice'),
    'pulse_low': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #203 rst_n = 0; #1 rst_n = 1; end\n', 'twice'),
    # gstack/09: the falling edge of the clock comes in the instant of the reset, so the wait ends at once
    'no_length': (ONE.format(rst=0, rst_n=0) + D + '  initial begin repeat (2) @(negedge clk); rst_n = 1; #50 rst_n = 0; @(negedge clk) rst_n = 1; end\n', 'same instant'),
    'no_length_high': (ONE.format(rst=0, rst_n=1) + D + '  initial begin repeat (2) @(negedge clk); #50 rst = 1; @(negedge clk) rst = 0; end\n', 'same instant'),
    # gstack/10: the wrapper sees one change of the reset, that is back when its tick comes
    'echo_0': (ONE.format(rst=0, rst_n=1) + D + '  initial #42 rst = 1;\n  always @(posedge rst) #0 rst = 0;\n', 'given and taken away'),
    'echo_0_low': (ONE.format(rst=0, rst_n=0) + D + '  initial begin #22 rst_n = 1; #120 rst_n = 0; end\n  always @(negedge rst_n) if ($time > 30) #0 rst_n = 1;\n', 'given and taken away'),
    'declared_1': (ONE.format(rst=1, rst_n=1) + D + '  initial #42 rst = 0;\n', None),
    'falls_early': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #2 rst_n = 0; #30 rst_n = 1; end\n', None),
    # its edge comes and goes before the first edge of the clock
    'pulse_early': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #1 rst = 1; #2 rst = 0; end\n', 'given and taken away'),
    'pulse_early_low': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #1 rst_n = 0; #2 rst_n = 1; end\n', 'given and taken away'),
    # gstack/03: an input that answers the outputs goes back to the value it had
    'answers': (ONE.format(rst=0, rst_n=1).replace('reg [7:0] d = 0;', 'wire [7:0] d = q == 7 ? 8 : 7;') +
                '  always begin repeat (4) @(posedge clk); rst <= 1; @(posedge clk) rst <= 0; end\n', None),
    'clock_starts_1': (ONE.format(rst=0, rst_n=0).replace('clk = 0', 'clk = 1') + D + '  initial #33 rst_n = 1;\n', None),
    'force': (ONE.format(rst=0, rst_n=1) + D + '  initial begin #203 force dut.q = 8\'h55; #30 $finish; end\n', 'scritta da fuori'),
}

# the forms on chips/sel.v (gstack/06 and 07): an input that no register reads, and a bench that gives everything in one `initial`
SEL = """  reg clk, rst_n; reg [7:0] d, pick; wire [7:0] y;
  sel dut(.clk(clk), .rst_n(rst_n), .d(d), .pick(pick), .y(y));
  watch w(.clk(clk), .rst_n(rst_n), .d(d), .pick(pick), .y(y));
  always #5 clk = ~clk;
"""
INIT = '  initial begin clk = {clk}; rst_n = 0; d = 8\'h55; pick = 1; #12 rst_n = 1; #2000 $finish; end\n'
SELS = {
    'unread_eq': (SEL + INIT.format(clk=0) + '  always @(posedge clk) pick = pick + 1;\n' + D, None),
    'read_eq': (SEL + INIT.format(clk=0) + '  always @(posedge clk) begin pick = pick + 1; d = d + 1; end\n', '`=`'),
    'one_initial': (SEL + INIT.format(clk=1) + D, None),
    'one_initial_0': (SEL + INIT.format(clk=1) + '  initial #0 d = 3;\n', '`=`'),
}


def watch_n5(chip):
    if chip is None:
        ports = ['clka', 'clkb', 'rst', 'rst_n', 'x', 'ya', 'yb', 'yc']
    else:
        ports = T10.CHIP_ALTRI[chip][2]
    return K.watcher('fnx_guscio', [(n, 1 if n.startswith(('clk', 'rst')) else 8) for n in ports])


def main(folder, only=''):
    jobs = []       # (name, chip file, top, clocks, bench text, seeds, must stop, word)
    for name, (_text, clocks, lines, *rest) in T10.FORME.items():
        first, other = (rest + [None, None])[:2]
        file, top = (T10.CHIP_ALTRI[other][0], T10.CHIP_ALTRI[other][3]) if other else (T10.CHIP, 'due')
        jobs.append((name, file, top, clocks, T10.banco_sv(lines, first, other) + watch_n5(other), T10.SEMI, name in STOPPED, ''))
    ports = [('clk', 1), ('rst', 1), ('rst_n', 1), ('d', 8), ('q', 8), ('p', 8), ('s', 8)]
    for name, (text, word) in MORE.items():
        jobs.append((name, os.path.join(K.HERE, 'chips', 'mix.v'), 'mix', ['clk=2'], '`timescale 1ns/1ns\nmodule tb;\n' + text + 'endmodule\n' +
                     K.watcher('watch', ports), (1,), word is not None, word or ''))
    ports = [('clk', 1), ('rst_n', 1), ('d', 8), ('pick', 8), ('y', 8)]
    for name, (text, word) in SELS.items():
        jobs.append((name, os.path.join(K.HERE, 'chips', 'sel.v'), 'sel', ['clk=2'], '`timescale 1ns/1ns\nmodule tb;\n' + text + 'endmodule\n' +
                     K.watcher('watch', ports), (1,), word is not None, word or ''))
    if only:
        jobs = [j for j in jobs if j[0] in only.split(',')]
    wrappers = {}
    for _n, file, top, clocks, *_x in jobs:
        wrappers.setdefault((file, tuple(clocks)), (os.path.join(folder, f'wrapper{len(wrappers)}'), top))
    K.objects(os.path.join(folder, 'common'))
    with cf.ThreadPoolExecutor(4) as pool:
        for key, (rc, out) in zip(wrappers, pool.map(lambda w: K.generate(wrappers[w][0], wrappers[w][1], [w[0]], w[1], ['--senza-confronto']), wrappers)):
            if rc:
                print(f'WRONG: no wrapper for {key}: {out[-600:]}')
                return 1
        rows = list(pool.map(lambda j: one(folder, wrappers, *j), jobs))
    for x in rows:
        print(x)
    bad = sum(x.startswith('WRONG') for x in rows)
    print(f'{len(rows)} forms, {bad} wrong')
    return int(bad > 0)


def one(folder, wrappers, name, file, top, clocks, text, seeds, stops, word):
    d = os.path.join(folder, name)
    os.makedirs(d)
    bench = os.path.join(d, 'tb.sv')
    with open(bench, 'w') as fh:
        fh.write(text)
    try:
        a = K.build(os.path.join(d, 'c'), [bench], chip=[file])
        b = K.build(os.path.join(d, 'w'), [bench], wrapper=wrappers[file, tuple(clocks)][0], top=top, common=os.path.join(folder, 'common'))
        notes = []
        for s in seeds:
            ra, rb = (os.path.join(d, f'{x}{s}') for x in 'cw')
            K.run(a, ra, f'+seme={s}')
            _rc, out = K.run(b, rb, f'+seme={s}')
            message, when = K.stopped(out)
            chip, wrapper = K.seen(ra), K.seen(rb)
            diff = K.difference(chip, wrapper, when)
            if diff or (message is not None) != stops or word not in (message or '') or len(chip) < 40:
                return f'WRONG {name} seed {s}: {diff}; stop: {message} at {when}; {out[-200:] if not message else ""}'
            notes.append(f'stopped at {when}' if stops else f'{len(chip)} instants the same')
            why = f' ({message[:110]})' if stops else ''
        return f'ok {name}: {", ".join(notes)}{why}'
    except K.TestError as e:
        return f'WRONG {name}: {e}'


if __name__ == '__main__':
    K.main(main)
