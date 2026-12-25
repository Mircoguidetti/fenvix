#!/usr/bin/env python3
"""Random test of what a bench can reach inside the chip by name (G1, change of method after review rounds 30 and 31).

Rounds 30 and 31 found the same kind of defect three times: a bench `bind` (or a hierarchical read) uses a name of
the chip's scope that the wrapper does not have, and Verilator makes an implicit net equal to 0 instead of stopping
(signals, constants, enum literals, package names seen with an `import`), or the copy of the instance tree gives the
bound instances in another order. This script writes random chips made of every kind of declaration we know, asks
for each name in every form we know, and compares the chip with the wrapper.

For each seed: one random chip, genera.py once, and the references below. The chip has a random subset of the ITEMS
in the top module and another in the sub-module (since round 32, that found two defects this script could not see:
names shared by the two modules with different meanings, so some names of the sub-module are renamed to names of the
top one, instance names too; and parameters with ranges, dimensions and signs), random imports, random instance
arrays and generate loops up, down, with a step and with an `if` on the step, and sub-modules with different
parameter values, whose contents depend on them. Then
1. each reference (a bind connection into the top or into a sub-module, a hierarchical read, a name used from inside
   the bound module) is tried alone with `verilator --lint-only` on the chip and on the wrapper;
2. the references both sides accept go in one bench, built and run with the chip and with the wrapper: the lines
   must be the same. The bench also has binds with no connection that print %m, and reads the outputs of the chip at
   time 0, at each change and at the end.

Classes for a reference: chip_no (the chip does not accept it: no reference), stop (the wrapper does not build and
says a FNX_GUSCIO name or "Found definition of 'N' as a GENBLOCK", or, for a function called through its generate block,
"Can't find definition of 'F' in dotted task/function: 'G.F'"), stop_unnamed (it does not build, with another
message: a written limit), both (it goes in the bench of step 2). For a chip: genera_stop, same, other_order (the same
lines in another order: the order in which bound instances start is the simulator's choice, RISULTATI.md round 33),
WRONG (the lines differ), WRONG_BUILD (step 2 does not build with the wrapper).
3. up to two parameters of the top module are overridden, with the same value in another width, sign or type or with
another value: the same classes (since round 33: an 8-bit -3 for -3 passed, and the chip changed).
Since round 34 the chip also has up to four outputs of the forms OUTPUTS (what they do at time 0), cells with the
escaped names of a netlist, and parameters whose default is written in other ways.

Usage: fuzz_scope.py --genera PATH/genera.py --work DIR --seeds FIRST:LAST [-j 3] [--items a,b,...]
Writes WORK/summary.txt and prints the counts. Exit 0 only if every class is chip_no, stop, both, same or other_order.
"""
import argparse
import concurrent.futures
import os
import random
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fuzz_env import ENGINE, HERE, PYTHON, TOOLS, VL  # noqa: E402

BIN = os.path.join(TOOLS, 'inst', 'bin', 'verilator_bin')
ENV = {**os.environ, 'VERILATOR_ROOT': os.path.realpath(os.path.join(TOOLS, 'inst', 'share', 'verilator'))}

# kind: (declaration lines, [expressions that use it]); § is a number that makes the names unique, # a small value
ITEMS = {
    'wire': (['wire [7:0] w§ = d + 8\'d#;'], ['w§', 'w§ + 8\'d1', 'w§[3:0]']),
    'reg': (['reg [7:0] r§ = 8\'d#;', 'always @(posedge clk) r§ <= r§ + 8\'d1;'], ['r§', '{r§[0], r§[7:1]}']),
    'mem': (['reg [7:0] m§ [0:3];', 'always @(posedge clk) m§[d[1:0]] <= d;'], ['m§[1]']),
    'integer': (['integer n§ = #;', 'always @(posedge clk) n§ <= n§ + 1;'], ['n§[7:0]', 'n§']),
    'localparam': (['localparam LP§ = #;'], ['LP§', 'd == LP§']),
    'localparam_t': (['localparam logic [7:0] LT§ = 8\'d#;'], ['LT§']),
    'specparam': (['specparam SP§ = #;'], ['SP§']),
    'genvar': (['genvar gv§;'], ['gv§']),
    'enum': (['typedef enum logic [2:0] {EA§ = 3\'d#, EB§ = 3\'d7} e§_t;', 'e§_t es§;',
              'always @(posedge clk) es§ <= d[0] ? EA§ : EB§;'], ['EA§', 'es§ == EB§', '$bits(e§_t)', 'e§_t\'(3\'d7)']),
    'enum_unused': (['typedef enum logic [2:0] {UA§ = 3\'d#, UB§ = 3\'d7} u§_t;'], ['UA§', 'UB§']),
    'enum_anon': (['enum logic [2:0] {NA§ = 3\'d#, NB§ = 3\'d7} ns§;', 'always @(posedge clk) ns§ <= NB§;'],
                  ['NA§', 'ns§ == NB§']),
    'enum_range': (['typedef enum logic [2:0] {R§[2:4]} x§_t;'], ['R§3', 'R§2']),
    'enum_struct': (['typedef struct packed {enum logic [2:0] {SA§ = 3\'d#, SB§ = 3\'d7} f; logic [1:0] g;} s§_t;'],
                    ['SA§', '$bits(s§_t)']),
    'localparam_type': (['localparam type d§_t = logic [#:0];'], ['$bits(d§_t)', 'd§_t\'(d)']),
    'typedef': (['typedef logic [4:0] t§_t;'], ['$bits(t§_t)', 't§_t\'(d)']),
    'function': (['function automatic logic [7:0] f§(input logic [7:0] a); return a + 8\'d#; endfunction'],
                 ['f§(d)', 'f§(8\'d1)', 'f§']),
    'let': (['let l§ = d + 8\'d#;'], ['l§', 'l§()']),
    'gen_if': (['if (1) begin : g§', '  wire [7:0] gw = d + 8\'d#;', '  localparam GP = #;',
                '  typedef enum logic [1:0] {GA§, GB§} gt_t;', 'end'], ['g§.gw', 'g§.GP', 'GB§', 'gw']),
    'gen_import': (['if (1) begin : gi§', '  import fs_pkg2::*;', '  wire [7:0] gz = P2A;', 'end'],
                   ['P2A', 'gi§.gz', 'P2EB']),
    'fun_import': (['function automatic logic [7:0] fi§(); import fs_pkg2::P2A; return P2A; endfunction'], ['P2A']),
    'inst': (['wire [7:0] iy§;', 'fs_leaf u§(.clk(clk), .a(d), .y(iy§));'], ['iy§', 'u§.y', 'u§.LK', 'u§.LEB']),
    'mid': (['wire [7:0] dy§;', 'fs_mid v§(.clk(clk), .a(d), .y(dy§));'], ['dy§', 'v§.b.t', 'v§.y']),
    'array_up': (['fs_leaf au§ [0:2] (.clk(clk), .a(d), .y());'], ['au§[1].y']),
    'array_down': (['fs_leaf ad§ [3:1] (.clk(clk), .a(d), .y());'], ['ad§[1].y']),
    'loop_up': (['for (genvar i = 0; i < 3; i = i + 1) begin : lu§', '  fs_leaf u(.clk(clk), .a(d), .y());', 'end'],
                ['lu§[1].u.y']),
    'loop_down': (['for (genvar i = 3; i >= 1; i = i - 1) begin : ld§', '  fs_leaf u [1:0] (.clk(clk), .a(d), .y());',
                   'end'], ['ld§[3].u[0].y']),
    'loop_step': (['for (genvar i = 6; i >= 0; i = i - 2) begin : ls§', '  if (1) begin : k',
                   '    fs_leaf u(.clk(clk), .a(d), .y());', '  end', 'end'], ['ls§[2].k.u.y']),
    'loop_if': (['for (genvar i = 0; i < 4; i = i + 1) begin : li§', '  if (i == #) begin : ka',
                 '    fs_mid u(.clk(clk), .a(d), .y());', '  end else begin : kb',
                 '    fs_leaf u(.clk(clk), .a(d), .y());', '  end', 'end'], ['li§[0].kb.u.y']),
    'if_same': (['if (# > 2) begin : is§', '  fs_leaf u(.clk(clk), .a(d), .y());', 'end else begin : is§',
                 '  fs_mid u(.clk(clk), .a(d), .y());', 'end'], ['is§.u.y']),
    'loop_same': (['for (genvar i = 0; i < 3; i = i + 1) begin : lq§', '  if (i == #) fs_mid u(.clk(clk), .a(d), .y());',
                   '  else fs_leaf u(.clk(clk), .a(d), .y());', 'end'], ['lq§[0].genblk1.u.y']),
    'type_list': (['localparam type p§_t = logic [#:0], o§_t = logic [2:0];'], ['$bits(p§_t)', '$bits(o§_t)', "o§_t'(d)"]),
    'type_enum': (['localparam type c§_t = enum logic [2:0] {CA§ = 3\'d#, CB§ = 3\'d7};'], ['CA§', 'CB§', '$bits(c§_t)']),
    'enum_array': (['typedef enum logic [2:0] {ZA§ = 3\'d#, ZB§ = 3\'d7} z§_t;', 'typedef z§_t [1:0] zz§_t;'],
                   ['$bits(zz§_t)', 'ZB§', '$bits(z§_t)']),
    'fun_pkg': (['function automatic fs_pkg::pe_t fp§(input logic [1:0] a); return fs_pkg::PE2; endfunction'],
                ["fp§(2'd1)", 'fp§']),
    'gen_fun': (['if (1) begin : gf§', '  function automatic logic [7:0] ff§(input logic [7:0] a); return a + 8\'d#; endfunction',
                 'end'], ['ff§(d)', 'gf§.ff§(d)']),
    'struct': (['struct packed {logic [2:0] sm; logic [1:0] sn;} sv§;', 'assign sv§ = d[4:0];'],
               ['sv§.sm', 'sv§']),
    'enum_var': (['typedef enum logic [1:0] {EV§, EW§} ev§_t;', 'ev§_t ve§;', 'always @(posedge clk) ve§ <= EW§;'],
                 ['ve§.name()', 've§', 've§ == EW§']),
    'named_block': (['logic [7:0] no§;', 'always @(posedge clk) begin : nb§', '  logic [7:0] nv;', "  nv = d + 8'd#;",
                     '  no§ <= nv;', 'end'], ['nb§.nv', 'no§']),
    'netlist': (['fs_leaf \\nl§[0] (.clk(clk), .a(d), .y());', 'fs_mid \\nl§[1] (.clk(clk), .a(d), .y());',
                 'fs_leaf \\nl§[3] (.clk(clk), .a(d), .y());', 'fs_mid \\nm§[0][1] (.clk(clk), .a(d), .y());',
                 'fs_leaf \\nm§ (.clk(clk), .a(d), .y());'], ['\\nl§[3] .y', '\\nm§[0][1] .y']),
    'escaped': (['wire [7:0] \\x//§  = d + 8\'d#; wire [7:0] xx§ = d;'], ['\\x//§ ', 'xx§']),
}
TREE = {'inst', 'mid', 'array_up', 'array_down', 'loop_up', 'loop_down', 'loop_step', 'loop_if',
        'if_same', 'loop_same', 'netlist'}    # not in the leaf
NOT_IN_LEAF = TREE | {'mem'}  # the converter does not take a memory in a generate block (v0 limit)
# outputs of the top module: lines that drive the output o§ (# a small value)
OUTPUTS = {
    'tied': ["assign o§ = 8'd#;"],
    'tied_comb': ["wire [7:0] ow§ = 8'd#; always_comb o§ = ow§;"],
    'tied_cell': ["fs_pass os§(.a(8'd#), .y(o§));"],
    'declared': ["logic [7:0] or§ = 8'd#; assign o§ = or§;", 'always @(posedge clk) or§ <= or§ + d;'],
    'initial': ["logic [7:0] or§; initial or§ = 8'd#; assign o§ = or§;", 'always @(posedge clk) or§ <= d;'],
    'initial_port': ["initial o§ = 8'd#;", 'always @(posedge clk) o§ <= d;'],
    'initial_0': ["initial o§ = '0;", 'always @(posedge clk) o§ <= d;'],
    'both_same': ["logic [7:0] or§ = 8'd#; initial or§ = 8'd#; assign o§ = or§;", 'always @(posedge clk) or§ <= d;'],
    'both_other': ["logic [7:0] or§ = 8'd#; initial or§ = 8'd#0; assign o§ = or§;", 'always @(posedge clk) or§ <= d;'],
    'not_taken': ["logic [7:0] or§ = 8'd#; initial if (# > 7) or§ = 8'd9; assign o§ = or§;",
                  'always @(posedge clk) or§ <= d;'],
    'comb': ["logic [7:0] or§; initial or§ = 8'd#; always_comb o§ = or§;", 'always @(posedge clk) or§ <= or§ + d;'],
    'star': ["logic [7:0] or§; initial or§ = 8'd#; always @* o§ = or§;", 'always @(posedge clk) or§ <= or§ + d;'],
    'cell': ["logic [7:0] or§; initial or§ = 8'd#; fs_pass os§(.a(or§), .y(o§));", 'always @(posedge clk) or§ <= d;'],
    'cell_reg': ["fs_count #(.V(#)) os§(.clk(clk), .a(d), .y(o§));"],
    'no_value': ['always @(posedge clk) o§ <= d;'],
}
# declarations of parameters of the top module: text, references
PARAMETERS = [
    ('parameter TP = 3, parameter type TT = logic [TP:0], parameter fs_pkg::pe_t TE = fs_pkg::PE1',
     ['TP', 'TP + 1', '$bits(TT)', "TT'(d)", 'TE']),
    ("parameter signed [7:0] TP = -8'sd3", ['TP', 'TP + 1', 'TP[0]', 'TP < 0']),
    ("parameter logic [0:7] TP = 8'h41, parameter logic [3:0][7:0] TQ = 32'h04030201", ['TP[0]', 'TQ[1]', 'TQ', 'TP']),
    ('parameter int unsigned TU = 7, parameter bit [3:0] TB = 5', ['TU > -1', '-TB', '$bits(TB)', 'TU']),
    ("parameter TN = 2, TM = 4'd9, parameter byte TC = -5", ['TN / 4', 'TM', '$bits(TM)', 'TC', 'TC < 0']),
    ("parameter TN = -3, TM = 4 | 1, TK = ~4'd6, parameter TS = TN * 2", ['TN / 2', 'TM', '$bits(TK)', 'TS < 0', 'TK']),
    ("parameter TZ = '0, TF = (5), TH = +6, parameter signed TG = 8'hFD, parameter unsigned TJ = -2",
     ['TZ', '$bits(TF)', 'TG < 0', 'TJ > 0', 'TH']),
    ("parameter fs_pkg::pe_t [1:0] TA = {fs_pkg::PE2, fs_pkg::PE1}, parameter integer TI = -4",
     ['TA[1]', 'TA', 'TI', 'TI > 0']),
]
PACKAGES = '''package fs_pkg;
  localparam logic [7:0] PA = 8'd5;
  parameter PB = 9;
  typedef enum logic [1:0] {PE0, PE1, PE2} pe_t;
  typedef logic [5:0] pt_t;
  function automatic logic [7:0] pf(input logic [7:0] a); return a + PA; endfunction
endpackage
package fs_pkg2;
  localparam logic [7:0] P2A = 8'd6;
  typedef enum logic [1:0] {P2EA, P2EB} p2_t;
  localparam logic [7:0] PA = 8'd44;
endpackage
'''
PKG_REFS = ['PA', 'PB', 'PE1', 'd[1:0] == PE2', '$bits(pt_t)', '$bits(pe_t)', 'pf(d)', 'P2A', 'P2EB', 'fs_pkg::PA',
            'fs_pkg2::PA']
IMPORTS = ['', '', 'import fs_pkg::*;', 'import fs_pkg::PA, fs_pkg::PE1;', 'import fs_pkg::*; import fs_pkg2::*;',
           'import fs_pkg::PA; import fs_pkg2::*;', 'import fs_pkg::*, fs_pkg2::P2A;']
LEAF_REFS = ['LK', 'LEB', 'st == LEA', '$bits(le_t)', 'st', 'a', 'y', 'PA', 'PE1', 'P2A', 'll',
             'LP', '$bits(LT)', '$bits(LU)', '$bits(LD)']


# (parameter, value) that a bench gives again in other widths, signs and types: the chip's logic changes with some
VALUES = {'TP = 3': ('TP', 3), "TP = -8'sd3": ('TP', -3), "TP = 8'h41": ('TP', 65), 'TU = 7': ('TU', 7), 'TB = 5': ('TB', 5),
          'TN = 2': ('TN', 2), "TM = 4'd9": ('TM', 9), 'TC = -5': ('TC', -5), 'TN = -3': ('TN', -3), 'TM = 4 | 1': ('TM', 5),
          "TK = ~4'd6": ('TK', 9), 'TS = TN * 2': ('TS', -6), 'TI = -4': ('TI', -4),
          "TZ = '0": ('TZ', 0), 'TF = (5)': ('TF', 5), 'TH = +6': ('TH', 6), "TG = 8'hFD": ('TG', -3), 'TJ = -2': ('TJ', -2)}


def overrides(r, par):
    """Two random (parameter, expression) of the top module: the default value in another form, or another value."""
    xs = [v for k, v in VALUES.items() if re.search(re.escape(k) + r'(?!\w)', par)]
    out = []
    for n, v in r.sample(xs, min(2, len(xs))):
        out.append((n, r.choice([str(v), f"{'-' if v < 0 else ''}8'sd{abs(v)}", f"32'h{v & 0xffffffff:x}", f"8'h{v & 255:x}",
                                 f"4'd{v & 15}", f'{v} + 0', f'{v}.0', f"16'({v})", f"{v % 1000}'d1" if v > 0 else "'0",
                                 str(v + 1)])))
    return out


STOP = r"FNX_GUSCIO\w*|Found definition of '[^']*' as a GENBLOCK|Can't find definition of '[^']*' in dotted "


def declarations(r, kinds):
    """The ITEMS `kinds` -> (lines, references)."""
    lines, refs = [], []
    for j, k in enumerate(kinds):
        decl, uses = ITEMS[k]
        v = str(r.randint(1, 5))
        lines += ['  ' + x.replace('§', str(j)).replace('#', v) for x in decl]
        refs += [x.replace('§', str(j)) for x in uses]
    return lines, refs


def chip(r, items):
    """-> (chip text, references in the top scope, references in the leaf scope, overrides of its parameters, number
    of the outputs o0, o1...)."""
    def imports():
        x = r.choice(IMPORTS)
        return (x, '') if r.random() < 0.5 else ('', x)

    def subset(xs, p):
        kinds = [k for k in xs if r.random() < p]
        r.shuffle(kinds)
        return kinds
    head, body = imports()
    par, par_refs = r.choice([('', []), *PARAMETERS])
    par_names = [v[0] for k, v in VALUES.items() if re.search(re.escape(k) + r'(?!\w)', par)]
    lines, refs = declarations(r, subset(items, 0.3) or [r.choice(items)])
    refs = PKG_REFS + par_refs + refs
    own, own_refs = declarations(r, subset([k for k in items if k not in NOT_IN_LEAF], 0.15))
    own, own_refs = [re.sub(r'\bd\b(?!§)', 'a', x) for x in own], [re.sub(r'\bd\b', 'a', x) for x in own_refs]
    # names of the leaf that are also names of the top module, of any kind
    name = r'(?<![\w$\'\\.])[A-Za-z]+\d+(?:_t)?\b'
    packages = set(re.findall(name, PACKAGES))
    top_names = sorted(set(re.findall(name, ' '.join(lines))) - packages)
    names = sorted(set(re.findall(name, ' '.join(own))) - packages)
    for x in r.sample(names, min(3, len(names))):
        free = [y for y in top_names if y not in names]
        if free:
            y = r.choice(free)
            names.append(y)
            own, own_refs = ([re.sub(rf'(?<![\w$\'\\]){x}\b', y, z) for z in zs] for zs in (own, own_refs))
    lh, lb = imports()
    let = r.random() < 0.3
    leaf_par = r.random() < 0.6
    leaf = [f"module fs_leaf {lh} {'#(parameter LP = 2, parameter type LT = logic [6:0], LU = logic [1:0]) ' if leaf_par else ''}(input logic clk, input logic [7:0] a, output logic [7:0] y);", f'  {lb}',
            *(['  localparam type LD = logic [9:0];', '  if (LP > 2) begin : big', '    fs_sub s(.clk(clk), .a(a));',
               '  end else begin : low', '    fs_sub s [LP:1] (.clk(clk), .a(a));', '  end'] if leaf_par else []),
            "  localparam LK = 3;", "  typedef enum logic [1:0] {LEA, LEB} le_t;", '  le_t st;',
            *(['  let ll = a + 8\'d2;'] if let else []), *own,
            '  always @(posedge clk) begin st <= a[0] ? LEB : LEA; y <= a + LK; end', 'endmodule']
    sub = ['module fs_sub(input logic clk, input logic [7:0] a);', '  logic [7:0] h;', '  always @(posedge clk) h <= a;',
           'endmodule'] if leaf_par else []
    mid = ['module fs_mid(input logic clk, input logic [7:0] a, output logic [7:0] y);',
           '  if (1) begin : b', '    logic [7:0] t;', '    fs_leaf w(.clk(clk), .a(a), .y(t));', '  end',
           '  fs_leaf z [0:1] (.clk(clk), .a(a), .y());', '  assign y = b.t;', 'endmodule']
    if leaf_par:    # versions of the leaf: a constant, or the step of a loop
        def version(x):
            before = lines[:i]      # inside a loop: a `for` with no `end` of its own after it
            step = max((j for j, y in enumerate(before) if y.startswith('  for (genvar i')), default=-1) > \
                max((j for j, y in enumerate(before) if y == '  end'), default=-1)
            return x if r.random() < 0.3 else x.replace('fs_leaf ', f'fs_leaf #(.LP({"i + 1" if step else r.randint(1, 4)})) ')
        for i, x in enumerate(lines):
            lines[i] = version(x)
        mid = [x if 'fs_leaf' not in x else x.replace('fs_leaf ', f'fs_leaf #(.LP({r.randint(1, 4)})) ') for x in mid]
    outs = [r.choice(list(OUTPUTS)) for _ in range(r.randint(0, 4))]
    drive = ['  ' + re.sub(r'#(?!\()', v, x.replace('§', str(j))) for j, k in enumerate(outs) for v in [str(r.randint(1, 5))]
             for x in OUTPUTS[k]]
    ports = ''.join(f', output logic [7:0] o{j}' for j in range(len(outs)))
    top = [f"module fs {head} {f'#({par}) ' if par else ''}(input logic clk, input logic [7:0] d, output logic [7:0] q{ports});",
           f'  {body}', *lines, *drive,
           *[f'  localparam logic [7:0] fs_k{x} = {x} / 4;' for x in par_names], f"  initial q = 8'd{r.choice([0, 9])};",
           f"  always @(posedge clk) q <= q + d{''.join(f' + fs_k{x}' for x in par_names)};", 'endmodule']
    small = ['module fs_pass(input logic [7:0] a, output logic [7:0] y); assign y = a; endmodule',
             'module fs_count #(parameter V = 0) (input logic clk, input logic [7:0] a, output logic [7:0] y);',
             '  initial y = V; always @(posedge clk) y <= y + a;', 'endmodule'] if ports else []
    mods = [leaf, mid, sub, small]
    parts = [*mods, top] if r.random() < 0.6 else [top, *mods]
    return PACKAGES + '\n'.join('\n'.join(x) for x in parts) + '\n', refs, LEAF_REFS + own_refs, overrides(r, par), len(outs)


def references(refs, leaf, has):
    """-> [(form, expression)], each written in the bench by line()."""
    out = [('bind', x) for x in refs] + [('read', x) for x in refs if re.match(r'[A-Za-z_][\w.\[\]]*(\(\))?\Z', x)]
    out += [('up', x) for x in refs if re.match(r'[A-Za-z_][\w]*\Z', x)]
    if re.search(r'fs_(leaf|mid) .*\(\.clk', has.split('module fs ')[1].split('endmodule')[0]):
        out += [('leaf', x) for x in leaf] + [('leafc', x) for x in leaf]
    return out


def line(j, form, x):
    if form == 'bind':
        return [], f'bind fs fs_monc #({j}) u_c{j}(.clk(clk), .x({x}));'
    if form == 'leaf':
        return [], f'bind fs_leaf fs_monc #({j}) u_c{j}(.clk(clk), .x({x}));'
    if form == 'leafc':      # no port of the chip module in the connections
        return [], f'bind fs_leaf fs_monx #({j}) u_c{j}(.x({x}));'
    if form == 'read':
        return [], f'initial #17 $display("{j} read %0d", dut.{x});'
    return [f'module fs_up{j}; initial #17 $display("{j} up %m %0d", {x}); endmodule'], f'bind fs fs_up{j} u_u{j}();'


def bench(refs, over=None, outs=0):
    mods, body = [], []
    names = [f'o{j}' for j in range(outs)]
    show = ' '.join(f'{x} %0d' for x in names)
    for j, (form, x) in refs:
        m, b = line(j, form, x)
        mods += m
        body.append('  ' + b)
    return '\n'.join(['module fs_monc #(parameter ID = 0) (input logic clk, input logic [31:0] x);',
                      '  always @(negedge clk) $display("%0d %m %0d", ID, x);', 'endmodule',
                      'module fs_monx #(parameter ID = 0) (input logic [31:0] x);',
                      '  initial #17 $display("%0d %m %0d", ID, x);', 'endmodule',
                      'module fs_mon; initial $display("mon %m"); endmodule', *mods,
                      'module tb;', "  logic clk = 0; logic [7:0] d = 8'd3; logic [7:0] q;",
                      f"  fs {f'#(.{over[0]}({over[1]})) ' if over else ''}dut(.clk(clk), .d(d), .q(q){''.join(f', .{x}({x})' for x in names)});",
                      *([f"  wire [7:0] {', '.join(names)};", f'  initial $display("time 0 {show}", {", ".join(names)});',
                         f'  initial #21 $display("time 21 {show}", {", ".join(names)});',
                         *(f'  always @({x}) $display("%0t {x} changes to %0d", $time, {x});' for x in names)]
                        if outs else []),
                      *([f'  initial #1 $display("{over[0]} %0d %0d %0d", dut.{over[0]}, $bits(dut.{over[0]}), dut.{over[0]} < 0);']
                        if over else []),
                      '  always @(q) $display("%0t q changes to %0d", $time, q);', '  always #5 clk = ~clk;', *body,
                      '  bind fs_leaf fs_mon u_mon();', '  bind fs_mid fs_mon u_mon();', '  bind fs fs_mon u_mon();',
                      '  initial begin #12 d = 8\'d8; #20 $display("q %0d", q); $finish; end', 'endmodule']) + '\n'


def lint(d, srcs):
    x = subprocess.run([BIN, '--lint-only', '--timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', 'tb',
                        *srcs], capture_output=True, text=True, cwd=d, env=ENV)
    return x.returncode, '\n'.join(y for y in x.stderr.splitlines() if y.startswith('%Error'))


def build_run(d, name, srcs, extra=()):
    o = os.path.join(d, f'obj-{name}')
    b = subprocess.run([*VL, '-Mdir', o, *srcs, *extra], capture_output=True, text=True, cwd=d)
    open(os.path.join(d, f'build-{name}.log'), 'w').write(b.stdout + b.stderr)
    if b.returncode:
        return None, b.stdout + b.stderr
    try:
        x = subprocess.run([os.path.join(o, 'Vtb')], capture_output=True, text=True, cwd=d, timeout=60)
    except subprocess.TimeoutExpired:
        return None, 'timeout'
    shutil.rmtree(o, ignore_errors=True)
    open(os.path.join(d, f'run-{name}.log'), 'w').write(x.stdout + x.stderr)
    return x.returncode, [y for y in x.stdout.splitlines() if y and not y.startswith(('-', 'guscio '))]


def compare(d, name, text, sv, lib):
    """One bench with the chip and with the wrapper -> (class, note)."""
    open(os.path.join(d, f'{name}.sv'), 'w').write(text)
    c, cout = build_run(d, f'{name}-chip', ['fs.sv', f'{name}.sv'])
    w, wout = build_run(d, f'{name}-wrap', [*sv, 'gen/guscio_fs.cpp', os.path.join(HERE, 'guscio_comune.cpp'),
                                            os.path.join(HERE, 'nomi.cpp'), f'{name}.sv'],
                        ['-CFLAGS', f'-I{HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}', '-LDFLAGS',
                         '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{lib}'])
    if c != 0:
        return 'chip_bench_fails', str(cout)[-200:]
    if w != 0:
        return 'WRONG_BUILD', str(wout)[-300:].replace('\n', ' ')
    if cout == wout:
        return 'same', f'{len(cout)} lines'
    if sorted(cout) == sorted(wout):
        return 'other_order', f'{len(cout)} lines'
    i = next((i for i, (a, b) in enumerate(zip(cout, wout)) if a != b), min(len(cout), len(wout)))
    return 'WRONG', f'line {i}: chip {cout[i:i + 1]} wrapper {wout[i:i + 1]}'


def one_seed(seed, genera, work, lib, items):
    r = random.Random(seed)
    d = os.path.join(work, f's{seed}')
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    text, refs, leaf, overs, outs = chip(r, items)
    open(os.path.join(d, 'fs.sv'), 'w').write(text)
    g = subprocess.run([PYTHON, '-I', genera, '--top', 'fs', '--verilog', 'fs.sv', '-o', 'gen', '--senza-confronto'],
                       capture_output=True, text=True, cwd=d)
    open(os.path.join(d, 'genera.log'), 'w').write(g.stdout + g.stderr)
    if g.returncode:
        why = [y for y in (g.stdout + g.stderr).splitlines() if y.startswith('genera.py:')]
        return [(seed, 'chip', 'genera_stop', (why or ['?'])[0][:200])]
    sv = [os.path.join('gen', 'guscio_fs.sv')]
    res, both = [], []
    for j, (form, x) in enumerate(references(refs, leaf, text)):
        tb = f'ref{j}.sv'
        open(os.path.join(d, tb), 'w').write(bench([(j, (form, x))]))
        c, _e = lint(d, ['fs.sv', tb])
        w, e = lint(d, [*sv, tb]) if c == 0 else (0, '')
        if c:
            cls = 'chip_no'
        elif w:
            cls = 'stop' if re.search(STOP, e) else 'stop_unnamed'
        else:
            cls = 'both'
            both.append((j, (form, x)))
        os.remove(os.path.join(d, tb))
        res.append((seed, f'{form} {x}', cls, e.splitlines()[0][:160] if cls == 'stop_unnamed' and e else ''))
    res.append((seed, 'chip', *compare(d, 'tb', bench(both, outs=outs), sv, lib)))
    for j, (n, v) in enumerate(overs):
        tb = f'over{j}.sv'
        open(os.path.join(d, tb), 'w').write(bench([], (n, v)))
        c, _e = lint(d, ['fs.sv', tb])
        w, e = lint(d, [*sv, tb]) if c == 0 else (0, '')
        if c:
            cls, note = 'chip_no', ''
        elif w:
            cls, note = ('stop' if re.search(STOP, e) else 'stop_unnamed'), e.splitlines()[0][:160] if e else ''
        else:
            cls, note = compare(d, f'over{j}', bench([], (n, v), outs), sv, lib)
        res.append((seed, f'override {n} {v}', cls, note))
    return res


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--genera', required=True)
    a.add_argument('--work', required=True)
    a.add_argument('--seeds', required=True)
    a.add_argument('--items', default=','.join(ITEMS))
    a.add_argument('-j', type=int, default=3)
    x = a.parse_args()
    work = os.path.abspath(x.work)
    lib = os.path.join(work, 'lib')
    os.makedirs(lib, exist_ok=True)
    sha = subprocess.run(['sha256sum', ENGINE], capture_output=True, text=True).stdout.split()[0]
    subprocess.run(['g++', '-std=c++17', '-O2', '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha}"', ENGINE, '-o',
                    os.path.join(lib, 'libmotore.so')], check=True)
    first, last = (int(y) for y in x.seeds.split(':'))
    counts = {}
    with open(os.path.join(work, 'summary.txt'), 'w') as s, concurrent.futures.ThreadPoolExecutor(x.j) as ex:
        for res in ex.map(lambda k: one_seed(k, os.path.abspath(x.genera), work, lib, x.items.split(',')),
                          range(first, last + 1)):
            for seed, what, cls, note in res:
                k = (what if what == 'chip' else 'override' if what.startswith('override') else 'reference') + ' ' + cls
                counts[k] = counts.get(k, 0) + 1
                s.write(f's{seed} | {what} | {cls} | {note}\n')
            s.flush()
    print('\n'.join(f'{k}: {v}' for k, v in sorted(counts.items())))
    bad = [k for k in counts if k.split()[1] in ('genera_stop', 'chip_bench_fails', 'stop_unnamed', 'WRONG', 'WRONG_BUILD')]
    return 1 if bad or not counts.get('chip same') else 0


if __name__ == '__main__':
    sys.exit(main())
