#!/usr/bin/env python3
"""Every wire of the whole CL that goes from one clock to another, from the netlist that Yosys makes of the top on the ports of AWS.

   crossings.py                 the list; rc 1 if one is outside the modules written for it (core-v4-shell/rtl/fnxk_cross.sv)
   crossings.py --faults        the same on copies of the circuit with a wire put outside on purpose: each must be found
   crossings.py --cells FILE    also writes registers and crossings for the fake Vivado of the constraints (aws/try_constraints.py)
   --save                       results/crossings.txt        --rtl DIR   another folder with the files of ours

How: every register and memory port has a clock, followed back to a port of the top or to the output of the MMCM. From the inputs of each, back
through the logic up to the registers, memories and ports that feed it: one with another clock is a crossing. Allowed:
   register      `from` of a fnxk_cross -> `meta` of the same one, with nothing between them; more than one bit only for the pointers of a queue
   row           `mem` of a fnxk_fifo -> `out` of the same one
   locked        the MMCM -> `meta` of u_locked;   MMCM reset   a register of u_control -> the MMCM
And of each receiving chain: `meta` feeds only the next register, there are at least three, all with ASYNC_REG."""
import argparse
import collections
import json
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import own_rtl  # noqa: E402

make_rtl = own_rtl.make_rtl
ROOT, LAB = make_rtl.HERE, make_rtl.LAB
YOSYS = os.environ.get('YOSYS') or os.path.join(os.environ.get('DEST', '/home/claude/strumenti'), 'venv-yosys', 'bin', 'yowasp-yosys')
AWS = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
SHELL, CORE = 'clk_main_a0', 'clk_core'
CLOCK = 'a clock'                                                    # a clock read as if it were data: it belongs to nobody
Q = 'u_crossing.g_queues.'
NLOT = 64                                                            # of the top


def netlist(rtl, crossing=1, flat=True):
    """the top, 2 x 2 cores, flat (or every module, with their levels), before any mapping: names are still the ones of the source"""
    d = tempfile.mkdtemp(prefix='crossings-')
    try:
        cl = [f for f in make_rtl.cl_files(rtl) if not f.endswith('.vlt')]
        assert not any('xilinx_models' in f or '/bench/' in f for f in cl), 'a file of the bench is in the list for Vivado'
        files = [os.path.join(AWS, 'hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv'), *cl, os.path.join(HERE, 'netlist_stubs.sv')]
        for f in [*files, os.path.join(AWS, 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'), os.path.join(AWS, 'hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh'),
                  os.path.join(LAB, 'fase3/f2/fnx_cl_f2_defines.vh'), os.path.join(LAB, 'scambio-pcim/rtl/fnxs_crc.svh'), os.path.join(rtl, 'fnxk_clock_cfg.vh'), os.path.join(rtl, make_rtl.base.SIZES)]:
            shutil.copy(f, d)
        names = ' '.join(os.path.basename(f) for f in files)
        r = subprocess.run([YOSYS, '-Q', '-T', '-p', f'read_slang --threads 1 {"" if flat else "--keep-hierarchy "}--top fnx_cl_f2 -GNX=2 -GNY=2 -GCROSSING={crossing} --blackboxed-module MMCME4_ADV --blackboxed-module BUFG {names}; '
                            f'hierarchy -check -top fnx_cl_f2; proc; {"flatten; opt_clean; check -assert" if flat else "opt_clean"}; write_json n.json'], cwd=d, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError('Yosys: ' + (r.stdout + r.stderr)[-1500:])
        m = json.load(open(os.path.join(d, 'n.json'), encoding='utf-8'))['modules']
        return m['fnx_cl_f2'] if flat else m
    finally:
        shutil.rmtree(d, ignore_errors=True)


BITWISE = {'$mux', '$and', '$or', '$xor', '$xnor', '$not', '$bwmux', '$pos'}
Reg = collections.namedtuple('Reg', 'name clock')                    # name: path of the register, or `port x`, `mem x`, `mmcm x`


class Net:
    def __init__(self, m):
        self.m, self.source, self.comes, self.sinks, self.problems, self.attr = m, {}, {}, [], [], {}
        cells = m['cells']
        drive = {}
        for n, c in cells.items():
            for p, d in c['port_directions'].items():
                if d == 'output':
                    drive.update((b, (n, p)) for b in c['connections'][p] if isinstance(b, int))
        ports = {b: n for n, p in m['ports'].items() if p['direction'] == 'input' for b in p['bits']}
        clocks = {}

        def clock(b):
            if b not in clocks:
                x, buffers = b, 0
                while x in drive and cells[drive[x][0]]['type'] == 'BUFG':
                    x, buffers = cells[drive[x][0]]['connections']['I'][0], buffers + 1
                n = drive.get(x)
                clocks[b] = CORE if n and cells[n[0]]['type'] == 'MMCME4_ADV' and n[1] == 'CLKOUT0' else ports.get(x) if not n else f'{n[0]}.{n[1]}'
                if clocks[b] == CORE and buffers != 1:
                    self.problems.append(f'{CORE} goes through {buffers} BUFG, not one')
                if clocks[b] not in (CORE, SHELL):
                    self.problems.append(f'a clock that is neither {SHELL} nor {CORE}: {clocks[b]}')
            return clocks[b]
        name = lambda n: re.sub(r'(\[[\d:]+\])+$', '', n.removeprefix('$driver$'))     # Yosys cuts a register assigned in pieces
        for b, n in ports.items():
            self.source[b] = Reg('port ' + n, CLOCK if n in ('clk_main_a0', 'clk_hbm_ref') else SHELL)
        writers = {}
        for n, c in cells.items():
            if c['type'] == '$memwr_v2':
                if int(c['parameters']['CLK_ENABLE'], 2) != 1:
                    self.problems.append(f'a memory written without a clock: {n}')
                writers.setdefault(c['parameters']['MEMID'].lstrip('\\'), set()).add(clock(c['connections']['CLK'][0]))
        for n, w in writers.items():
            if len(w) > 1:
                self.problems.append(f'memory {n} written with two clocks')
        for n, c in cells.items():
            t, k = c['type'], c['connections']
            ins = [(p, b) for p, bs in k.items() if c['port_directions'][p] == 'input' for b in bs if isinstance(b, int)]
            if t == 'BUFG':
                self.source[k['O'][0]] = Reg('buffer ' + n, CLOCK)
                continue
            if t in ('$scopeinfo', '$meminit_v2', '$meminit', '$check', '$print', '$assert'):
                continue
            if re.fullmatch(r'\$(a|s|ad|sd|al)?dffe?(sr)?e?|\$dffsre?|\$sdffce', t):
                r = Reg(name(n), clock(k['CLK'][0]))
                if set(k) & {'ARST', 'AD', 'ALOAD', 'SET', 'CLR'}:
                    self.problems.append(f'a register with an asynchronous reset: {r.name}')
                for i, b in enumerate(k['Q']):
                    if isinstance(b, int):
                        self.source[b] = r
                self.sinks += [(r, p, i, b) for p, bs in k.items() if p not in ('CLK', 'Q') for i, b in enumerate(bs) if isinstance(b, int)]
            elif t == '$memwr_v2':
                r = Reg('mem ' + c['parameters']['MEMID'].lstrip('\\'), clock(k['CLK'][0]))
                self.sinks += [(r, p, 0, b) for p, b in ins if p != 'CLK']
            elif t == '$memrd_v2':
                mem = c['parameters']['MEMID'].lstrip('\\')
                key = 'mem ' + mem
                self.source[key] = Reg(key, next(iter(writers.get(mem, {None}))))   # nobody writes it: a table
                if int(c['parameters']['CLK_ENABLE'], 2):
                    r = Reg('read ' + mem, clock(k['CLK'][0]))
                    self.source.update((b, r) for b in k['DATA'] if isinstance(b, int))
                    self.sinks += [(r, p, 0, b) for p, b in ins if p != 'CLK'] + [(r, 'content', 0, key)]
                else:
                    inputs = [b for _p, b in ins] + [key]
                    self.comes.update((b, inputs) for b in k['DATA'] if isinstance(b, int))
            elif t == 'MMCME4_ADV':
                if ports.get(k['CLKIN1'][0]) != 'clk_hbm_ref' or k['CLKIN1'][0] in drive:
                    self.problems.append('the input of the MMCM is not clk_hbm_ref')
                still = {'CLKINSEL': '1', 'PWRDWN': '0', 'DEN': '0', 'DWE': '0', 'PSEN': '0', 'PSINCDEC': '0', 'CDDCREQ': '0'}
                self.problems += [f'{p} of the MMCM is not {v}' for p, v in still.items() if k.get(p) != [v]]
                if k['CLKFBIN'] != k['CLKFBOUT']:
                    self.problems.append('the MMCM has no feedback')
                self.source.update((b, Reg('mmcm ' + p, CLOCK if p != 'LOCKED' else 'none')) for p, bs in k.items() if c['port_directions'][p] == 'output' for b in bs if isinstance(b, int))
                self.sinks += [(Reg('mmcm ' + p, 'none'), p, 0, b) for p, b in ins if p not in ('CLKIN1', 'CLKFBIN')]
            elif 'latch' in t or not t.startswith('$') or t in ('$sr', '$ff'):
                self.problems.append(f'a cell this program does not know: {t} {n}')
            else:
                for p, bs in k.items():
                    if c['port_directions'][p] == 'output':
                        for i, b in enumerate(bs):
                            if isinstance(b, int):
                                self.comes[b] = [k[q][i] for q in k if q != p and (len(k[q]) > i) and not (q == 'S' and t == '$mux') and isinstance(k[q][i], int)] + \
                                    ([x for x in k['S'] if isinstance(x, int)] if t == '$mux' else []) if t in BITWISE and all(len(k[q]) == len(bs) for q in k if q != 'S') \
                                    else [x for _p, x in ins]
        self.sinks += [(Reg('port ' + n, SHELL), n, i, b) for n, p in m['ports'].items() if p['direction'] == 'output' for i, b in enumerate(p['bits']) if isinstance(b, int)]
        for n, x in m['netnames'].items():
            self.attr[n] = x['attributes']
        self.memo = {}

    def domains(self, b):
        """the clocks that feed a bit, through any logic"""
        stack = [b]
        while stack:
            x = stack[-1]
            if x in self.memo:
                stack.pop()
                continue
            if x in self.source:
                c = self.source[x].clock
                self.memo[x] = frozenset([c] if c else [])
                stack.pop()
                continue
            missing = [y for y in self.comes.get(x, ()) if y not in self.memo]
            if missing:
                if len(stack) > 200000:
                    raise RuntimeError('a loop of logic')
                stack += missing
            else:
                self.memo[x] = frozenset().union(*(self.memo[y] for y in self.comes.get(x, ())))
                stack.pop()
        return self.memo[b]

    def feeding(self, b, clock):
        """the registers with another clock than `clock` that feed a bit, and whether the bit is directly the output of one"""
        seen, stack, out = set(), [b], set()
        while stack:
            x = stack.pop()
            if x in seen:
                continue
            seen.add(x)
            if x in self.source:
                if self.source[x].clock not in (clock, None):
                    out.add(self.source[x])
            else:
                stack += self.comes.get(x, ())
        return out, b in self.source


def crossings(net):
    """{(from, to, direct): number of bits}"""
    out = collections.Counter()
    for r, _p, _i, b in net.sinks:
        if net.domains(b) - {r.clock}:
            regs, direct = net.feeding(b, r.clock)
            for x in regs:
                out[x, r, direct] += 1
    return out


def judge(net, found):
    """(the list in words, what is wrong)"""
    lines, bad = [], sorted(set(net.problems))
    width = collections.Counter(r.name for r in net.source.values())
    for (a, b, direct), n in sorted(found.items()):
        x, y = a.name, b.name
        cross = x.removesuffix('.from') if x.endswith('.from') else None
        queue = y.removesuffix('.out') if y.endswith('.out') else None
        if cross and x.startswith(Q) and y == cross + '.u_in.meta' and direct:
            pointer = re.fullmatch(re.escape(Q) + r'u_\w+\.u_[wr]', cross) and cross.rpartition('.')[2] in ('u_w', 'u_r') and f'mem {cross.rpartition(".")[0]}.mem' in {s.name for s in net.source.values() if isinstance(s, Reg)}
            kind = 'pointer of a queue' if pointer else 'register'
            if width[x] > 1 and not pointer:
                bad.append(f'{width[x]} bits through one fnxk_cross that is not a pointer: {cross}')
        elif queue and y.startswith(Q) and x == f'mem {queue}.mem':
            kind = 'row of a queue'
        elif x == 'mmcm LOCKED' and y == Q + 'u_control.u_locked.meta' and direct:
            kind = 'locked'
        elif x == Q + 'u_control.restart' and y == 'mmcm RST' and direct:
            kind = 'reset of the MMCM'
        else:
            kind = 'OUTSIDE'
            bad.append(f'outside the modules of the crossing: {x} ({a.clock}) -> {y} ({b.clock}), {"directly" if direct else "through logic"}')
        lines.append(f'{kind:20s}{a.clock:>12s} -> {b.clock:12s} {n:5d}  {x} -> {y}')
    # nothing may be missing either: ten queues, each with its row and two pointers, and what goes with the generator
    kinds = collections.Counter(x[:20].strip() for x in lines)
    wanted = {'row of a queue': 10, 'pointer of a queue': 20, 'register': 4, 'locked': 1, 'reset of the MMCM': 1}
    bad += [f'{kinds[k]} crossings of the kind <{k}>, they must be {n}' for k, n in wanted.items() if kinds[k] != n]
    # and the queue of the credits never waits: 7 credits under way for each of the NLOT lots (fnx4_passo.sv), eight rows a lot
    rows = {n: x['size'] for n, x in net.m.get('memories', {}).items() if n.startswith(Q)}
    bad += [f'{n} has {v} rows' for n, v in sorted(rows.items()) if v != (8 * NLOT if n == Q + 'u_cred.mem' else 32)] + (['the queues have no memories'] if len(rows) != 10 else [])
    # the receiving chains
    chains = sorted({r.name.removesuffix('.meta') for r in net.source.values() if r.name.endswith('.meta')})
    if not chains:
        bad.append('there is not one receiving chain')
    users = collections.defaultdict(set)
    for r, p, i, b in net.sinks:
        if b in net.source and net.source[b].name.endswith('.meta'):
            users[net.source[b].name].add((r.name, p))
    logic = {net.source[b].name for bs in net.comes.values() for b in bs if b in net.source and net.source[b].name.endswith('.meta')}
    for c in chains:
        if users[c + '.meta'] != {(c + '.settled', 'D')} or c + '.meta' in logic:
            bad.append(f'the first register of {c} feeds something else than the second')
        if width[c + '.settled'] < 2 * width[c + '.meta']:
            bad.append(f'{c}: fewer than three registers')
        for reg in ('meta', 'settled'):
            if net.attr.get(f'{c}.{reg}', {}).get('ASYNC_REG') != 'TRUE':
                bad.append(f'{c}.{reg} without ASYNC_REG')
    return lines, bad, chains


X, C, K, T = 'fnxk_crossing.sv', 'fnxk_control.sv', 'fnxk_cross.sv', 'fnx_cl_f2.sv'
FAULTS = [                                                           # (what, file, old, new, what the program must say)
    ('a data bus that goes round the queue', X, '.r_data({f_cr_a, f_cr_lotto}));', '.r_data({f_cr_a}));\n    assign f_cr_lotto = c_cr_lotto;', r'outside .*cr_lotto|outside .*u_m4'),
    ('a control signal that goes straight to the other side', X, '    assign c_tx_pronto = tx_room && !closed_c;', '    assign c_tx_pronto = tx_room && !closed_c && open;', 'outside .*u_control.st'),
    ('a reset that goes straight to the other side', X, '    assign rst_c_n = !rst_c;', '    assign rst_c_n = !rst_c && rst_f_n;', 'outside .*rst_n_qq'),
    ('logic between the two registers of a crossing', K, '.d(from), .q(q_b)', '.d(from ^ {W{clk_a_logic}}), .q(q_b)', 'outside .*through logic'),
    ('several bits through one crossing', C, 'fnxk_cross u_in_reset (.clk_a(clk_c), .next_a(in_reset && hold_c && &held), .now_a(), .clk_b(clk_f), .q_b(in_reset_f));',
     'logic [5:0] many; fnxk_cross #(.W(6)) u_in_reset (.clk_a(clk_c), .next_a(held), .now_a(), .clk_b(clk_f), .q_b(many)); assign in_reset_f = &many;', '6 bits through one fnxk_cross'),
    ('the exchange on the clock of the cores', T, 'exchange_shell u_exchange (.clk(clk_main_a0)', 'exchange_shell u_exchange (.clk(clk_core)', 'outside'),
    ('the bridge reads a port of the shell', T, '.clk(clk_core), .rst_n(rst_n_core),', '.clk(clk_core), .rst_n(rst_n_core && rst_main_n),', 'outside .*port rst_main_n'),
    ('no ASYNC_REG', K, '(* ASYNC_REG = "TRUE" *) logic [N-1:1]', 'logic [N-1:1]', 'without ASYNC_REG'),
    ('two registers in place of three', K, 'parameter int N = 3,                         // registers', 'parameter int N = 2,                         // registers', 'fewer than three'),
    ('the first register is used', K, 'assign q = settled[N-1];', 'assign q = settled[N-1] & meta;', 'feeds something else'),
    ('`locked` used without a crossing', C, '.d(locked), .q(locked_f));', '.d(locked), .q());\n  assign locked_f = locked;', 'outside .*LOCKED'),
    ('the MMCM on another clock', 'fnxk_clock.sv', '.CLKIN1(clk_hbm_ref)', '.CLKIN1(clk_main_a0)', 'input of the MMCM'),
    ('the MMCM without its feedback', 'fnxk_clock.sv', '.CLKFBIN(feedback)', ".CLKFBIN(1'b0)", 'no feedback'),
    ('the MMCM switched off', 'fnxk_clock.sv', ".PWRDWN(1'b0)", ".PWRDWN(1'b1)", 'PWRDWN of the MMCM'),
    ('the MMCM on its second input', 'fnxk_clock.sv', ".CLKINSEL(1'b1)", ".CLKINSEL(1'b0)", 'CLKINSEL of the MMCM'),
    ('a queue of the credits for 4 lots', T, '.NLOT(NLOT)) u_crossing', '.NLOT(4)) u_crossing', 'u_cred.mem has 32 rows'),
    ('no BUFG', 'fnxk_clock.sv', 'BUFG u_bufg (.I(clk_out), .O(clk_core));', 'assign clk_core = clk_out;', 'goes through 0 BUFG'),
    ('a clock made with logic', T, '.clk_c(clk_core), .rst_c_n', '.clk_c(clk_core && rst_n_qq), .rst_c_n', 'a clock that is neither'),
    ('a clock read as data', C, '  assign lost = st == LOST;', '  logic tick;\n  always_ff @(posedge clk_f) tick <= clk_c;\n  assign lost = st == LOST || tick;', 'outside .*buffer'),
    ('the clock of the shell read as data', C, '  assign lost = st == LOST;', '  logic tick;\n  always_ff @(posedge clk_f) tick <= clk_f;\n  assign lost = st == LOST || tick;', 'outside .*port clk_main_a0'),
    ('a queue written with the wrong clock', X, 'fnxk_fifo #(.W(24)) u_cr (\n      .w_clk(clk_c)', 'fnxk_fifo #(.W(24)) u_cr (\n      .w_clk(clk_f)', 'outside'),
]


def fault(n):
    what, path, old, new, expected = FAULTS[n]
    d = tempfile.mkdtemp(prefix='crossings-fault-')
    try:
        rtl = os.path.join(d, 'rtl')
        shutil.copytree(make_rtl.RTL, rtl)
        p = os.path.join(rtl, path)
        text = make_rtl.base.change(open(p, encoding='utf-8').read(), [(old, new)], path)
        if 'clk_a_logic' in text:
            text = text.replace('  logic [W-1:0] from = {W{INIT}};', '  logic [W-1:0] from = {W{INIT}};\n  logic clk_a_logic;\n  always_ff @(posedge clk_a) clk_a_logic <= ^from;')
        with open(p, 'w', encoding='utf-8') as f:
            f.write(text)
        try:
            net = Net(netlist(rtl))
            _l, bad, _c = judge(net, crossings(net))
        except RuntimeError as e:
            return False, what, f'it does not get to the list: {e}'
        hit = [b for b in bad if re.search(expected, b)]
        return bool(hit), what, hit[0] if hit else f'not seen; it says {bad[:2]}'
    finally:
        shutil.rmtree(d, ignore_errors=True)


def vivado(name):
    """the name Vivado gives to a register or memory: levels with /, but blocks `generate` (g_...) with a dot"""
    return re.sub(r'(^|/)(g_\w+)/', r'\1\2.', name.replace('.', '/')) + '_reg'


def write_cells(net, found, path):
    """for aws/try_constraints.py: `cell NAME CLOCK ASYNC_REG` for every register bit, `path FROM TO` for every crossing"""
    bits = collections.defaultdict(list)
    for b, r in net.source.items():
        if isinstance(b, int) and r.clock in (SHELL, CORE) and not r.name.startswith(('port', 'mmcm', 'read')):
            bits[r].append(b)
    with open(path, 'w', encoding='utf-8') as f:
        name = lambda r, i: vivado(r.name.removeprefix('mem ')) + (f'[{i}]' if len(bits[r]) > 1 else '')
        for r, bs in bits.items():
            asyn = int(net.attr.get(r.name, {}).get('ASYNC_REG') == 'TRUE')
            f.writelines(f'cell {name(r, i)} {r.clock} {asyn}\n' for i in range(len(bs)))
        for r in {r for r in net.source.values() if r.name.startswith('mem ') and r.clock}:
            f.write(f'cell {vivado(r.name[4:])}_0_31_0_13 {r.clock} 0\n')
        for a, b, _d in found:
            if b.name.startswith('mmcm'):
                continue
            start = [f'pin {a.name}'] if a.name.startswith('mmcm') else [vivado(a.name[4:]) + '_0_31_0_13'] if a.name.startswith('mem ') else [name(a, i) for i in range(len(bits[a]))]
            for i in range(len(bits[b])):
                f.write(f'path {start[i] if len(start) > 1 else start[0]} {name(b, i)}\n'.replace('pin mmcm ', 'mmcm:'))


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--faults', action='store_true')
    a.add_argument('--save', action='store_true')
    a.add_argument('--rtl', default=make_rtl.RTL)
    a.add_argument('--cells')
    a = a.parse_args()
    if a.faults:
        with multiprocessing.get_context('fork').Pool(4) as pool:
            res = pool.map(fault, range(len(FAULTS)), chunksize=1)
        lines = [f'{"seen  " if ok else "UNSEEN"} {what}: {note}' for ok, what, note in res]
        lines.append(f'{sum(ok for ok, *_ in res)} of {len(res)} wires and registers put wrong on purpose are found')
        name, good = 'crossings_faults.txt', all(ok for ok, *_ in res)
    else:
        net = Net(netlist(a.rtl))
        found = crossings(net)
        lines, bad, chains = judge(net, found)
        lines += ['WRONG ' + b for b in bad]
        clocks = collections.Counter(r.clock for r in set(net.source.values()) if not r.name.startswith(('port', 'mmcm')))
        lines.append(f'{sum(found.values())} bits cross, {len(found)} groups, {len(chains)} receiving chains; registers and memories: {clocks[SHELL]} on {SHELL}, {clocks[CORE]} on {CORE}; {len(bad)} wrong')
        if a.cells:
            write_cells(net, found, a.cells)
        name, good = 'crossings.txt', not bad and len(found) > 20
    print('\n'.join(lines))
    if a.save:
        with open(os.path.join(ROOT, 'results', name), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(not good)


if __name__ == '__main__':
    main()
