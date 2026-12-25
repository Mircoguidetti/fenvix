"""U5b, closing proof 5: a UVM test for each row of g1-g2/cases/g3/cases.txt and for each limit of RISULTATI-g3.md. The same
UVM bench (g3_pkg.sv) runs with the chip and with the wrapper; the lines that it prints must be the same, or the wrapper must
stop with the text of the row. A row where genera.py stops has no wrapper: its test runs with the chip, and the message of
genera.py is checked. The rows with the same Verilator options are built together, never two modules with the same name.

Usage: venv/bin/python -I prova_g3_uvm.py --gens DIR --work DIR [--only REGEX] [--jobs N]
DIR of --gens is the work folder of `g1-g2/prova_casi.sh DIR '^g3_'` (the wrappers); chips of the limits: genera.py runs here."""
import argparse
import concurrent.futures
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
G1 = os.path.realpath(os.path.join(HERE, '..', '..', 'g1-g2'))
CASES = os.path.join(G1, 'cases', 'g3')
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
UVM = f'{TOOLS}/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2020_3_2_nodpi.svh'
ENGINE = os.path.realpath(os.path.join(G1, '..', 'fase2', 'modello', 'motore.cpp'))

ZERO = '''  reg [3:0] a = 4'd9, b; initial b = 4'd12;
  wire [3:0] y0, y1, y2, n0, n1, n2, w0, w1, w2; wire o0, o1, o2;
  {top} d0(v.clk, 4'd5, y0, n0, o0, w0); {top} d1(v.clk, a, y1, n1, o1, w1); {top} d2(v.clk, b, y2, n2, o2, w2);
  always @(v.in) begin a = v.in[3:0]; b = v.in[7:4]; end
  assign v.out = {{o0, o1, o2, y0, y1, y2, n0, n1, n2, w0, w1, w2}};
  always @(y0) v.changes[0]++; always @(y1) v.changes[1]++; always @(y2) v.changes[2]++;
  always @(n0) v.changes[3]++; always @(n1) v.changes[4]++; always @(w0) v.changes[5]++; always @(w1) v.changes[6]++;
  always @(posedge o0) v.changes[7]++; always @(posedge o1) v.changes[8]++;'''
# folder of the case: top: ports `inputs | outputs`, NAME:WIDTH; `*` an input mostly at 0, `~` mostly at 1 (resets, enables);
# after a second `|` lines for the module that connects the chip. A text with a new line is the whole module
CHIPS = {
    'mix': {'mix': 'rst:1* in:8 sel:1 ra:4 we:1 | q:8 y:8 thru:8 fromreg:8 rd:8 sg:8 ready:1 half:9'},
    'edges': {'e': 'rst:1* en:1 step:4 | last:1 next:4 now:4 shown:4'},
    'loop': {'source': '''
  wire v0, v1, v2, v3, r0, r1, r2; wire [7:0] d0, d1, d2, d3, sent;
  wire rst = v.in[0], take = v.in[1];
  source s(.clk(v.clk), .rst(rst), .ready(r0), .valid(v0), .data(d0), .sent(sent));
  stage a(v.clk, rst, v0, d0, r0, v1, d1, r1), b(v.clk, rst, v1, d1, r1, v2, d2, r2);
  stage c(.clk(v.clk), .rst(rst), .in_valid(v2), .in_data(d2), .in_ready(r2), .out_valid(v3), .out_data(d3), .out_ready(take));
  assign v.out = {r0, r1, r2, v0, v1, v2, v3, d0, d1, d2, d3, sent};
  always @(r0) v.changes[0]++; always @(v3) v.changes[1]++; always @(d0) v.changes[2]++;'''},
    'types': {'t': '''
  import tp::*;
  st_t next, state; wire signed [9:2] s; wire [0:199] mixed; wire odd; wire signed [8:0] sum;
  t dut(.clk(v.clk), .want(st_t'(v.in[1:0])), .a(v.in[9:2]), .big(v.in[209:10]), .next(next), .state(state), .s(s), .mixed(mixed),
        .odd(odd), .sum(sum));
  assign v.out = {next, state, s, mixed, odd, sum, s < 0};
  always @(next) v.changes[0]++; always @(mixed) v.changes[1]++; always @(odd) v.changes[2]++; always @(sum) v.changes[3]++;'''},
    'clock_out': {'div': '''
  wire tick; wire [2:0] left; wire [7:0] q, y;
  div d(.clk(v.clk), .en(v.in[0]), .tick(tick), .left(left)); cnt c(.clk(tick), .left(left), .q(q), .y(y));
  assign v.out = {tick, left, q, y};
  always @(posedge tick) v.changes[0]++; always @(y) v.changes[1]++;'''},
    'at_zero': {x: '\n' + ZERO.format(top=x) for x in ('z', 'zi', 'zc')},
    'forced': {'f': "in:4 | y:4 q:4 twice:4 | always @(posedge v.do_force) if (FORCED == 0) force dut.y = 4'd7; else force dut.q = 4'd7;",
               'g': "in:4 | y:4 q:4 | always @(posedge v.do_force) force dut.q = 4'd6; always @(posedge v.do_release) release dut.q;"},
    'no_clock_change': {'k': 'a:8 b:8 | sum:8 more:1 q:8'},
    'memory_end': {'m': 'we:1 at:4 d:8 | now:8 other:8'},
    'blocking': {'eq': 'in:8 | y:8 z:8'},
    'constant_behind': {'cb': 'd:8 | q:8 one:1'},
    'mix_two_fpga': {'mix': 'rst:1* in:8 sel:1 ra:4 we:1 | q:8 y:8 thru:8 fromreg:8 rd:8 sg:8 ready:1 half:9'},
    'tri_state': {'spis': 'cs_n:1 load:1 tx:8 | miso:1 bitn:3 | pullup(o_miso);', 'scl_o': 'go:1~ | scl:1 busy:1 | pullup(o_scl);',
                  'bufo': 'en:1 d:1 | y:1 | pullup(o_y);', 'z1': 'a:4 e:1 | q:4 y:1',
                  'spi': 'cs_n:1 busy:1 d:8 load:1 | miso:1 | pullup(o_miso);', 'a': 'oe:1 sel:1 d:1 | y:1 | pullup(o_y);',
                  'pad': 'oe_n:1 d:1 | io:1 q:1 | pullup(o_io);'},
    'time_zero_forms': {'d1': 'v:1 off:4 | r:1', 'd2': 'v:1 d:16 | wide:72', 'p_c': 'a:1 b:1 sel:2 | grant:8 ready:1'},
    'clock_as_data': {'gck': 'en:1 | co:1 gc:1 q:4'},
    'pull': {'a': "d:1 | y:1 r:1 | assign o_y = v.in[8] ? 1'b0 : 1'bz;"},
    'constant_read': {'k': "in:4 | mask:4 y:4 q:4 | always @(posedge v.do_force) force dut.mask = 4'hc; always @(posedge v.do_release) release dut.mask;",
                      'fc': "in:4 | mask:4 y:4 | always @(posedge v.do_force) force dut.mask = 4'hc; always @(posedge v.do_release) release dut.mask;"},
    'idle': {'i1': 'req:4 | idle:1 q:4', 'a5': 'req:4 | gnt:4 idx:2 idle:1 mask_n:4 one:1'},
    'first_changes': {'pe2': 'req:4 | idx:2 valid:1 last:2', 's1': 'r:8 s:2 en:1 | y:3 v:1 o:8', 's3': 'r:8 s:2 en:1 | g:4',
                      'fs1': 'rst_n:1~ v:1 b:1 | rdy:1 w:1'},
    'limits': {'chain': "in:4 | q:4 q2:4 | always @(posedge v.do_force) force dut.q = 4'd15; always @(posedge v.do_release) release dut.q;",
               'one_reader': '''
  // y0 has one reader, the `initial`; the other instance has the monitors
  wire [3:0] y0, y1;
  one_reader one(v.clk, 4'd9, y0); one_reader two(v.clk, v.in[3:0], y1);
  initial $display("G3 first %h", y0);
  assign v.out = y1; always @(y1) v.changes[0]++;'''},
}
# what the test of a row does, if not AFTER with 60 items (g3_pkg.sv)
CONFIG = {
    'g3_edges_nba': 'cfg.style = NBA;', 'g3_edges_same_instant': 'cfg.style = INSTANT;',
    'g3_edges_wait': 'cfg.style = FREE; cfg.items = 120; cfg.wait_bit = 0;', 'g3_edges_wait_flat': 'cfg.style = FREE; cfg.items = 120; cfg.wait_bit = 0;',
    'g3_loop': 'cfg.style = NBA; cfg.items = 200; cfg.rare = 1;', 'g3_loop_flat': 'cfg.style = NBA; cfg.items = 200; cfg.rare = 1;',
    'g3_clock_out': 'cfg.items = 200;', 'g3_clock_out_flat': 'cfg.items = 200;',
    'g3_no_edge': 'cfg.style = NO_EDGE;', 'g3_wall': 'cfg.style = NO_EDGE;',
    'g3_memory_end': 'cfg.items = 300;', 'g3_mix': 'cfg.items = 300;', 'g3_mix_two_fpga': 'cfg.items = 300;',
    'g3_force_logic': 'cfg.force_at = 52;', 'g3_force_logic_no_assert': 'cfg.force_at = 52;', 'g3_force_register': 'cfg.force_at = 52;',
    'g3_force_release_behind': 'cfg.force_at = 51; cfg.force_time = 1;', 'g3_force_constant': 'cfg.force_at = 51; cfg.force_time = 1;',
    'g3_force_constant_zero': 'cfg.force_at = 0; cfg.force_time = 3;',
}
# (test, folder, top, chip file, options, configuration, what must be true, limit of RISULTATI-g3.md)
# limit 8 (`#0`) is a defect of Verilator with a bench that writes the port itself (prove/verilator_zero_delay.sv); a UVM driver writes
# through a virtual interface, and there the chip gives the same lines with the two options (seen 25/12/2026): so they must be the same
LIMITS = [
    ('limit_1_race', 'mix', 'mix', 'mix.v', '', 'cfg.style = RACE; cfg.items = 200;', 'the chip alone changes with the options'),
    ('limit_1_race_flat', 'mix', 'mix', 'mix.v', '--public-flat-rw', 'cfg.style = RACE; cfg.items = 200;', 'the chip alone changes with the options'),
    ('limit_2_order', 'mix', 'mix', 'mix.v', '', 'cfg.two_monitors = 1;', 'same lines in any order'),
    ('limit_3_one_reader', 'limits', 'one_reader', 'one_reader.v', '', '', 'same but the first line'),
    ('limit_4_chain', 'limits', 'chain', 'chain.v', '', 'cfg.force_at = 51; cfg.force_time = 3;', 'only the outputs while forced differ'),
    ('limit_8_zero_delay', 'mix', 'mix', 'mix.v', '', 'cfg.style = ZERO_DELAY; cfg.items = 200;', 'ZERO'),
    ('limit_8_zero_delay_flat', 'mix', 'mix', 'mix.v', '--public-flat-rw', 'cfg.style = ZERO_DELAY; cfg.items = 200;', 'ZERO'),
]
# rows of cases.txt that UVM cannot show as they are, with the reason that the run must prove
WANT = {'g3_constant_behind_no_timing': 'no build NOTIMING',              # UVM itself needs --timing; g3_constant_behind has the same chip
        'g3_idle_arbiter': 'limit changes at time 0 as the chip with --public-flat-rw'}       # limits 3 and 7
# limits without a test of their own: where they are seen
ELSEWHERE = {'5': 'g3_tri_state*', '6': 'Verilator has two states and shows no X', '7': 'g3_zero_kept, g3_idle*, g3_changes_*',
             '9': 'it is the time of genera.py, not a value'}


def rows():
    """[{name, folder, tops, files, options, want, config}]"""
    got = []
    for x in open(os.path.join(CASES, 'cases.txt')):
        if x.strip() and not x.startswith('#'):
            n, folder, tops, files, _bench, options, _before, want = x.rstrip('\n').split('|')
            got.append(dict(name=n, folder=folder, tops=tops.split(), files=[os.path.normpath(os.path.join(CASES, folder, y)) for y in files.split()],
                            options=options, want=WANT.get(n, want), config=CONFIG.get(n, '')))
    left = (CONFIG.keys() | WANT.keys()) - {x['name'] for x in got}
    if left:
        sys.exit(f'CONFIG has rows that cases.txt has not: {sorted(left)}')
    for n, folder, top, f, options, config, want in LIMITS:
        d = HERE if folder == 'limits' else os.path.join(CASES, folder)
        got.append(dict(name=n, folder=folder, tops=[top], files=[os.path.join(d, f)], options=options, config=config,
                        want='same' if want == 'ZERO' else f'limit {want}'))
    said = set(re.findall(r'(?m)^(\d+)\. ', open(os.path.join(G1, '..', '..', '..', 'docs', 'rtl-fpga', 'g3-g4', 'RISULTATI-g3.md')).read()
                          .split('## Limiti')[1].split('\n## ')[0]))
    here = {x[0].split('_')[1] for x in LIMITS} | ELSEWHERE.keys() | {'4'}
    if said != here:
        sys.exit(f'limits of RISULTATI-g3.md without a test: {sorted(said ^ here)}')
    for x in got:
        if x['folder'] not in CHIPS or x['tops'][0] not in CHIPS[x['folder']]:
            sys.exit(f'{x["name"]}: no connection for {x["folder"]}/{x["tops"][0]}')
    return got


def modules(row):
    return {m for f in row['files'] for m in re.findall(r'(?m)^\s*module\s+(\w+)', open(f).read())}


def groups(all_rows):
    """[(name, options, wrapper too, rows)]: one build for the rows with the same options, without two chips that have a
    module with the same name"""
    got = []
    for x in all_rows:
        stops = x['want'].startswith('genera ')
        for g in got:
            others = [y for y in g['rows'] if y['files'] != x['files'] or y['folder'] != x['folder']]
            if g['options'] == x['options'] and g['stops'] == stops and not any(modules(x) & modules(y) for y in others):
                g['rows'].append(x)
                break
        else:
            got.append(dict(options=x['options'], stops=stops, rows=[x]))
    for k, g in enumerate(got):
        g['name'] = f'{k}{re.sub("[^a-z]+", "_", g["options"].lower()).rstrip("_")}{"_stops" if g["stops"] else ""}'
    return got


def holder(folder, top):
    """the module that connects a chip to the bench, and the masks of the inputs that rest at 0 and at 1"""
    text, rare, rare_n = CHIPS[folder][top], 0, 0
    if text.startswith('\n'):
        return f'module h_{top};\n  g3_if v();{text}\nendmodule\n', 0, 0
    parts = [x.strip() for x in text.split('|')]
    pins, lines, outs, at = ['.clk(v.clk)'], [], [], 0
    for x in parts[0].split():
        n, w = x.rstrip('*~').split(':')
        rare |= (1 << at) if x.endswith('*') else 0
        rare_n |= (1 << at) if x.endswith('~') else 0
        pins.append(f'.{n}(v.in[{at + int(w) - 1}:{at}])')
        at += int(w)
    at = 0
    for k, x in enumerate(parts[1].split()):
        n, w = x.split(':')
        lines.append(f'  wire [{int(w) - 1}:0] o_{n}; assign v.out[{at + int(w) - 1}:{at}] = o_{n}; always @(o_{n}) '
                     f'{"if ($time > 0) " if folder == "first_changes" else ""}v.changes[{k}]++;')
        pins.append(f'.{n}(o_{n})')
        at += int(w)
    lines += [f'  assign v.out[511:{at}] = 0;', f'  {top} dut({", ".join(pins)});'] + [f'  {x}' for x in parts[2:]]
    lines = [x.replace('FORCED == 0', '$test$plusargs("FORCE_LOGIC")') for x in lines]
    return f'module h_{top};\n  g3_if v();\n' + '\n'.join(lines) + '\nendmodule\n', rare, rare_n


def bench(group):
    got, tests, done = [], [], {}
    for x in group['rows']:
        top = x['tops'][0]
        if top not in done:
            text, *masks = holder(x['folder'], top)
            got.append(text)
            done[top] = masks
        rare, rare_n = done[top]
        tests.append(f'class {x["name"]} extends g3_test;\n  `uvm_component_utils({x["name"]})\n  function new(string name, uvm_component parent); '
                     f'super.new(name, parent); chip = "{top}"; endfunction\n  function void configure(); cfg.rare = {rare}; cfg.rare_n = {rare_n}; '
                     f'{x["config"]} endfunction\nendclass')
    return '\n'.join(got) + 'module tb;\n  import uvm_pkg::*; import g3_pkg::*;\n' + '\n'.join(tests) + '\n' + \
        '\n'.join(f'  h_{t} i_{t}();' for t in done) + '\n  initial begin\n' + \
        '\n'.join(f'    uvm_config_db#(virtual g3_if)::set(null, "", "{t}", i_{t}.v);' for t in done) + '\n    run_test();\n  end\nendmodule\n'


def wrappers(group, a):
    got = {}
    for x in group['rows']:
        for t in x['tops']:
            d = os.path.join(a.work, f'gen-{t}') if x['folder'] == 'limits' else os.path.join(a.gens, f'gen-g3-{x["folder"]}-{t}')
            got[t] = [f'{d}/guscio_{t}.sv', f'{d}/guscio_{t}.cpp']
    return [y for x in got.values() for y in x]


def build(group, kind, a):
    d = os.path.join(a.work, group['name'])
    out, log = os.path.join(d, kind), os.path.join(d, f'{kind}.log')
    chips = list(dict.fromkeys(f for x in group['rows'] for f in x['files']))
    files = chips if kind == 'chip' else [*wrappers(group, a), os.path.join(G1, 'guscio_comune.cpp'), os.path.join(G1, 'nomi.cpp'), ENGINE,
                                          '-CFLAGS', f'-I{G1}', '-CFLAGS', '-std=c++17']
    wall = group['options'] == 'WALL'         # every warning on the chip or the wrapper stops the build; not the ones on UVM and on the bench
    if '--public-flat-rw' in group['options']:    # only on the chip or the wrapper: on the classes of UVM the C++ does not build
        flat = os.path.join(d, f'{kind}.vlt')
        with open(flat, 'w') as fh:
            fh.write('`verilator_config\n' + ''.join(f'public_flat_rw -module "{m}" -var "*"\n' for m in sorted(
                {m for f in files if f.endswith(('.v', '.sv')) for m in re.findall(r'(?m)^\s*module\s+(\w+)', open(f).read())})))
        files.append(flat)
    options = ['-Wall', os.path.join(HERE, 'wall.vlt')] if wall else ['-Wno-lint', '-Wno-style', '-Wno-fatal', *group['options'].replace('--public-flat-rw', '').split()]
    r = subprocess.run(['verilator', '--binary', *([] if '--no-timing' in group['options'] else ['--timing']), '-j', '2', '--x-initial', '0',
                        '--x-assign', '0', '--top-module', 'tb', '-Mdir', out, *options, '-CFLAGS', '-O0',
                        UVM, os.path.join(HERE, 'g3_pkg.sv'), *files, os.path.join(d, 'tb.sv')], stdout=open(log, 'w'), stderr=subprocess.STDOUT)
    text = open(log).read()
    if 'MODDUP' in text:
        return f'two modules with the same name: {re.search(r".*MODDUP.*", text).group(0)[:200]}'
    return '' if r.returncode == 0 else 'does not build: ' + ' '.join(re.findall(r'%(?:Error|Warning).*|.*error:.*', text)[:2])[:400]


def run(row, group, kind, a):
    exe = os.path.join(a.work, group['name'], kind, 'Vtb')
    r = subprocess.run([exe, f'+UVM_TESTNAME={row["name"]}', '+UVM_NO_RELNOTES', *(['+FORCE_LOGIC'] if 'force_logic' in row['name'] else [])],
                       capture_output=True, text=True, timeout=100)
    out = r.stdout + r.stderr
    with open(os.path.join(a.work, group['name'], f'{row["name"]}.{kind}.txt'), 'w') as fh:
        fh.write(out)
    lines = [x for x in out.split('\n') if x.startswith('G3 ')]
    clean = r.returncode == 0 and re.search(r'UVM_ERROR :\s+0\b', out) and re.search(r'UVM_FATAL :\s+0\b', out) and any(x.startswith('G3 samples') for x in lines)
    return lines, bool(clean), out


def counts(lines):
    """the line of the counts at time 0: another chip of the same build can print before it"""
    return next(x for x in lines if x.startswith('G3 zero '))


def judge(row, chip, wrapper, seen):
    name, want = row['name'], row['want']
    if not chip[1]:
        return False, f'the chip does not run: {chip[2][-300:]}'
    if want.startswith('genera '):
        return True, want
    lines, clean, out = wrapper
    if want.startswith('fatal '):
        return not clean and want[6:] in out, want
    if not clean:
        return False, f'the wrapper does not end: {out[-300:]}'
    if want == 'same':
        return chip[0] == lines, f'same, {len(lines)} lines'
    seen[name] = chip[0], lines
    n = sum(x != y for x, y in zip(chip[0], lines))
    if 'any order' in want:
        return sorted(chip[0]) == sorted(lines), f'{want}, {n} lines of {len(lines)} in another place'
    if 'at time 0' in want:         # one count at time 0 may differ, by 1; main() looks for it in the chip with the other options
        a, b = ([re.sub(r"(changes) '\{.*?\}", r'\1', x) for x in y] for y in (chip[0], lines))
        x, y = ([int(k, 16) for k in re.findall(r"'h([0-9a-f]+)", counts(z))] for z in (chip[0], lines))
        u, v = ([int(k, 16) for k in re.findall(r"'h([0-9a-f]+)", z[-1])] for z in (chip[0], lines))
        off = [j - i for i, j in zip(x, y)]
        return a == b and [j - i for i, j in zip(u, v)] == off and set(off) <= {0, 1}, f'{want}: chip {x[:4]}, wrapper {y[:4]}'
    if 'first line' in want:
        a, b = ([x for x in y if not x.startswith('G3 first')] for y in (chip[0], lines))
        return a == b, f'{want}: chip "{chip[0][0]}", wrapper "{lines[0]}"'
    if 'while forced' in want:
        at = [int(x.split()[2]) for x, y in zip(chip[0], lines) if x != y and x.split()[1] == 'monitor']
        return len(chip[0]) == len(lines) and all(51 <= t <= 54 for t in at), f'{want}: times {at}, changes chip {chip[0][-2]}, wrapper {lines[-2]}'
    other = seen.get(name[:-5] if name.endswith('_flat') else name + '_flat')
    if not other:
        return True, f'{want}: see the other row; {n} lines of {len(lines)} different between chip and wrapper'
    k = sum(x != y for x, y in zip(chip[0], other[0]))
    return k > 0, f'{want}: {k} lines of the chip change with --public-flat-rw; {n} of {len(lines)} different between chip and wrapper'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--gens', required=True, type=os.path.abspath)
    ap.add_argument('--work', required=True, type=os.path.abspath)
    ap.add_argument('--only', default='.')
    ap.add_argument('--jobs', type=int, default=2)
    a = ap.parse_args()
    os.makedirs(a.work, exist_ok=True)
    everything = rows()
    chosen = [x for x in everything if re.search(a.only, x['name'])]
    pool = concurrent.futures.ThreadPoolExecutor(a.jobs)
    # the wrappers of the chips of the limits
    make = {t: x['files'] for x in chosen if x['folder'] == 'limits' for t in x['tops']}
    list(pool.map(lambda t: os.path.exists(f'{a.work}/gen-{t}/guscio_{t}.sv') or subprocess.run(
        [f'{TOOLS}/venv/bin/python', '-I', os.path.join(G1, 'genera.py'), '--top', t, '--verilog', *make[t], '-o', f'{a.work}/gen-{t}'],
        stdout=open(f'{a.work}/gen-{t}.log', 'w'), stderr=subprocess.STDOUT), make))
    all_groups = groups(chosen)
    todo = []
    for g in all_groups:
        os.makedirs(os.path.join(a.work, g['name']), exist_ok=True)
        with open(os.path.join(a.work, g['name'], 'tb.sv'), 'w') as fh:
            fh.write(bench(g))
        todo += [(g, k) for k in (('chip',) if g['stops'] else ('chip', 'wrapper'))]
    failed = {(g['name'], k): why for (g, k), why in zip(todo, pool.map(lambda x: build(*x, a), todo))}
    good, seen, chips_seen, report = 0, {}, {}, []
    for g in all_groups:
        bad = [f'{k} {failed[g["name"], k]}' for k in ('chip', 'wrapper') if failed.get((g['name'], k))]
        for x in g['rows']:
            if x['want'].startswith('no build ') and len(bad) == 2 and all(x['want'][9:] in b and 'uvm_pkg' in b for b in bad):
                report.append((x['name'], True, f'build {g["name"]}: UVM itself does not build with {g["options"]}: ' + x['want'][9:]))
                continue
            if bad:
                report.append((x['name'], False, g['name'] + ': ' + '; '.join(bad)))
                continue
            chip = run(x, g, 'chip', a)
            chips_seen[x['name']] = chip[0]
            wrapper = None if g['stops'] else run(x, g, 'wrapper', a)
            ok, text = judge(x, chip, wrapper, seen)
            if ok and g['stops']:
                logs = [f'{a.gens}/gen-g3-{x["folder"]}-{t}' for t in x['tops']]
                ok = all(os.path.exists(f'{y}.failed') and x['want'][7:] in open(f'{y}.log').read() for y in logs)
            report.append((x['name'], ok, f'build {g["name"]}: {text}'))
    # the count of g3_idle_arbiter at time 0 must be one that the chip gives with --public-flat-rw
    if 'g3_idle_arbiter' in seen and 'g3_idle_arbiter_flat' in chips_seen:
        k = next(i for i, x in enumerate(report) if x[0] == 'g3_idle_arbiter')
        report[k] = (report[k][0], report[k][1] and counts(seen['g3_idle_arbiter'][1]) == counts(chips_seen['g3_idle_arbiter_flat']), report[k][2])
    for n, ok, text in report:
        good += ok
        print(f'{n}: {"ok" if ok else "WRONG"}, {text}')
    for k, x in ELSEWHERE.items():
        print(f'limit {k}: {x}')
    print(f'{good} of {len(report)} tests as expected ({len(everything)} in the table), {len(all_groups)} groups of options')
    sys.exit(good != len(report))


if __name__ == '__main__':
    main()
