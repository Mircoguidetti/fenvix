#!/usr/bin/env python3
"""Random test of the wrapper's compile environment (G1, change of method after review rounds 27 and 28).

Rounds 25 to 28 kept finding the same kind of defect: the bench compiled with the wrapper sees a different
compilation environment than the bench compiled with the chip (macros, `ifdef, headers and their guards, -D/-U on
the command line, `timescale and the other directives, declarations outside the modules, module names). Instead of
another review round of the same kind, this script writes random chips and benches from those pieces and checks
every case: the bench with the wrapper must print the same lines as the bench with the chip, or the wrapper must
stop (genera.py stops, or the wrapper does not compile with a FNX_GUSCIO_FERMO name). Anything else is a defect.

For each seed: one random chip (one file, sometimes a header with a guard, sometimes a sub-module, sometimes a
declaration outside the modules), genera.py once, then VARIANTS benches, each with a random file before the chip
(or none), random directives at the top of the bench file after the chip, and random +define+/-U options.

Round 29 added: bodies that end with an empty line, comment lines with a backslash and lines that start with
`define in macro bodies, an `ifdef on a name made by a macro call through another macro, a chip package (and a
bench that imports it, defines its own K in the compilation unit, or has its own package with the same name),
`endmodule : name` labels, a declaration after a directive on the same line, and a #0 clock glitch.

Round 30 added: a package with its own `timescale and a task with a delay, before or after the top module; a
directive after `endmodule : name` or after a /*verilator ...*/ comment on the same line; a parameter of the top
module that the bench may change (#(.P()), #(), defparam, with -Wno-PINNOTFOUND); an inner signal that the bench
may read (dut.fz_cnt) or connect in a bind; binds with no connection into the top and into the sub-module.

Before round 31 added: a package with an enum type and an output port of that type, read by the bench with .name()
and $typename.

Since round 34: a file before the chip that includes the chip's header and then gives one of its macros another value,
and a second header, with a guard, that gives STEP a value, always or if nobody did (its guard can be defined by hand too).

Round 36 (the wrapper repeats the chip's directives, directives.py) added, from generators of their own that really
change with the seed (the ones of rounds 31 and 34 took a word of the generator's state that hardly does): strings in
macro values and in a macro of the header (also with a backslash, which the wrapper cannot compare), an `ifdef in the
arguments of a macro, the sub-module opened and closed by macros and in a file of its own, `begin_keywords, a chip file
without a last newline, an `include of a missing file in a branch not taken, a `timescale in the second header, that
header read inside the module, and a `timescale after the header in the file before the chip.

Round 37 added (`new_forms`; the reviewers of round 36 found these by hand): a macro the bench can give, made with
another macro that the chip changes between two uses; macro arguments on more lines, with a comment; a macro that makes a
string of its argument; a macro with `__LINE__ in the chip's package; a macro with an escaped name, defined twice; a comment
that is not UTF-8; an output that is constant (an `assign`, a cell, an `always_comb`) or a register that starts at 1,
whose changes the bench counts from time 0, with --public-flat-rw too. An error of the program inside genera.py's message
is a GENERA_ERROR.

Round 38 added (`text_forms`, change of method after two rounds that found only stops without a reason): macros with random
texts with strings, escapes, `__FILE__ and lists of arguments, which the bench can give with another text; comments for
Verilator and directives alone in an `ifdef, after `endpackage` and above the guard of a header; the class PROOF_STOP.

Classes: same (same lines), stop (the wrapper does not compile and an error line has a FNX_GUSCIO name, or, from
round 30, Verilator's "Found definition of 'N' as a GENBLOCK" on an inner name of the chip), stop_run (the wrapper
stops while running with its own message), genera_stop (genera.py
stops on the chip), discard (the chip itself does not build or run with that bench: no reference), WRONG (both run
and the lines differ), WRONG_BUILD (the chip builds and the wrapper does not, without a FNX_GUSCIO_FERMO name).
verilator_error (an internal error of Verilator 5.054 that the chip has too if it uses $fatal).
GENERA_ERROR (genera.py ends with a Python error). PROOF_STOP (genera.py stops because its own check found its wrapper
wrong: no wrong values, but a chip that a user cannot run).
WRONG, WRONG_BUILD, GENERA_ERROR and PROOF_STOP are defects to look at; each case keeps its files in WORK/sSEED/.

Usage: fuzz_env.py --genera PATH/genera.py --work DIR --seeds FIRST:LAST [--variants 4] [-j 3]
Writes WORK/summary.txt (one line per case) and prints the counts. Exit 1 if there is one of
them, or no case with the same lines.
"""
import argparse
import concurrent.futures
import os
import random
import re
import shutil
import subprocess
import sys

TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
VERILATOR = os.path.join(TOOLS, 'inst', 'bin', 'verilator')
PYTHON = os.path.join(TOOLS, 'venv', 'bin', 'python')
HERE = os.path.dirname(os.path.abspath(__file__))
ENGINE = os.path.join(HERE, '..', 'fase2', 'modello', 'motore.cpp')

NAMES = ['A', 'B', 'STEP', 'SEL', 'H_VH', 'TB_LONG', 'VERILATOR', 'SV_COV_OK', 'A_ON']
# mostly numbers, so that most chips build; a macro name, a bare name and nothing now and then
VALUES = ["8'd1", "8'd2", "8'd3", "8'd5", "8'd9"] * 3 + ['`A', '`B', 'A', 'STEP', '', '"A"', '{4\'d2, 4\'d1}']


def directives(r, depth=0, n=None):
    """A random list of preprocessor lines (and `timescale and friends) built from NAMES and VALUES."""
    out = []
    for _ in range(r.randint(0, 4) if n is None else n):
        k = r.random()
        x = r.choice(NAMES)
        if k < 0.25:
            out.append(f'`define {x} {r.choice(VALUES)}')
        elif k < 0.35:
            out.append(f'`undef {x}')
        elif k < 0.55 and depth < 2:
            out.append(f'`{r.choice(["ifdef", "ifndef"])} {x}')
            out += directives(r, depth + 1)
            if r.random() < 0.3:
                out.append(f'`elsif {r.choice(NAMES)}')
                out += directives(r, depth + 1)
            if r.random() < 0.5:
                out.append('`else')
                out += directives(r, depth + 1)
            out.append('`endif')
        elif k < 0.62:
            c = r.random()
            if c < 0.4:
                out += [f'`define {x} \\', f'  {r.choice(VALUES)}']
            elif c < 0.6:   # a body that ends with an empty line (round 29)
                out += [f'`define {x} \\', f'  {r.choice(VALUES)} \\', '']
            elif c < 0.8:   # a comment line with a backslash in the body (round 29)
                out += [f'`define {x} \\', '  // note \\', f'  {r.choice(VALUES)}']
            else:           # a body line that starts with `define (rounds 28 and 29)
                out += [f'`define {x} \\', f'`define {r.choice(NAMES)} {r.choice(VALUES)}']
        elif k < 0.70:
            y = r.choice(NAMES)
            out.append(f'`define {x} `ifdef {y} {r.choice(VALUES)} `else {r.choice(VALUES)} `endif')
        elif k < 0.74:
            out.append(f'`define {x} `ifdef {r.choice(NAMES)} `undef {r.choice(NAMES)} `endif')
        elif k < 0.80:
            out.append(r.choice(['`timescale 1ns/1ps', '`timescale 1us/1ns', '`timescale 10ns/10ns',
                                 '`timescale 1ps/1ps']))
        elif k < 0.84:
            out.append(r.choice(['`resetall', '`undefineall', '`default_nettype wire',
                                 '`unconnected_drive pull1', '`nounconnected_drive']))
        elif k < 0.86:
            out.append(f'`define SEL {r.choice(NAMES)}')
        elif k < 0.88:      # an `ifdef on a name made by a macro call, through another macro (round 29)
            out += ['`define USE(x) x``_ON', f'`define SEL2 `USE({r.choice(["A", "B"])})',
                    '`ifdef `SEL2', f'`define STEP {r.choice(VALUES)}', '`endif']
        elif k < 0.92:
            out.append('`include "fz_h.vh"')
        else:
            out.append(f'`define {x}')
    return out


def use_of(x):
    """A line in the bench that uses macro x if it is defined (prints its text)."""
    return f'`ifdef {x} $display("{x}=%s", `FZ_STR(`{x})); `else $display("no {x}"); `endif'


def chip(r, seed):
    """-> (files {name: text}, chip file names in order, top)."""
    files = {}
    head = directives(r)
    body = directives(r, n=r.randint(0, 2))
    tail = directives(r)
    sub = r.random() < 0.3
    unit = r.random() < 0.08
    pkg = r.random() < 0.25
    label = r.random() < 0.3
    param = r.random() < 0.3
    cnt = r.random() < 0.4
    pkg_after = pkg and r.random() < 0.4
    own = random.Random(f'{seed} chip')
    enum = pkg and not pkg_after and own.random() < 0.6
    end_dir = r.choice(['', '', '', ' `default_nettype wire', ' `unconnected_drive pull1', ' `nounconnected_drive',
                        ' `timescale 1us/1ns'])
    pkg_lines = []
    if pkg:
        pkg_lines = ([r.choice(['`timescale 1us/1ns', '`timescale 1ns/1ps', '`timescale 10ns/1ns'])]
                     if r.random() < 0.5 else []) + \
            ['package fz_pkg;', f"  localparam [7:0] PK = 8'd{r.choice([0, 2, 4])};",
             '  task automatic wait3(); #3; endtask',
             *(['  typedef enum logic [1:0] {E0, E1, E2, E3} e_t;'] if enum else []),
             'endpackage' + (' : fz_pkg' if label else '')]
    lines = head[:]
    if unit:
        lines.append(r.choice(["localparam [7:0] FZ_UNIT = 8'd4;",
                               "`default_nettype wire localparam [7:0] FZ_UNIT = 8'd4;",   # round 29
                               "`resetall localparam [7:0] FZ_UNIT = 8'd4;"]))
    if pkg and not pkg_after:
        lines += pkg_lines
    sub_lines, macro_sub, sub_file = [], own.random() < 0.3, own.random() < 0.3
    if sub:
        sub_lines = ['module fz_sub(input [7:0] a, output [7:0] y);', "  assign y = a + 8'd16;",
                     'endmodule' + (' : fz_sub' if label else '') +
                     r.choice(['', ' /*verilator lint_off UNUSEDSIGNAL*/']) + r.choice(['', end_dir])]
        if macro_sub:
            sub_lines = ['`define FZ_MOD(n) module n(input [7:0] a, output [7:0] y);', '`define FZ_END endmodule',
                         '`define FZ_NAME(x) fz_``x', '`FZ_MOD(`FZ_NAME(sub))', *sub_lines[1:-1],
                         '`FZ_END' + sub_lines[-1][len('endmodule'):]]
        if not sub_file:
            lines += sub_lines
    lines += [f"module fz{' #(parameter [7:0] P = 8' + chr(39) + 'd1)' if param else ''}"
              f"(input clk, input [7:0] d, output reg [7:0] q{', output fz_pkg::e_t e' if enum else ''});", *body,
              '`ifdef STEP', '  localparam [7:0] K = `STEP;', '`else', "  localparam [7:0] K = 8'd1;", '`endif',
              '`ifdef SEL', "  localparam [7:0] J = 8'd32;", '`else', "  localparam [7:0] J = 8'd0;", '`endif',
              '  wire [7:0] y;']
    lines += ['  fz_sub s(.a(d), .y(y));'] if sub else ['  assign y = d;']
    if cnt:
        lines += ["  reg [7:0] fz_cnt = 8'h00;", "  always @(posedge clk) fz_cnt <= fz_cnt + 8'd1;"]
    if enum:
        lines += ['  initial e = fz_pkg::E1;', '  always @(posedge clk) e <= fz_pkg::e_t\'(d[7:6] + e + 2\'d1);']
    pick, log, inside = own.random() < 0.25, own.random() < 0.3, own.random() < 0.15
    if pick:
        lines = ['`define FZ_PICK(a) a', '`define FZ_SEL(n, a, b) `ifdef n a `else b `endif', *lines]
    if log:
        lines += ['  always @(posedge clk) begin `FZ_LOG("q")', '  end']
        lines = [own.choice(['`define FZ_LOG(m) if (0) $display("%s", m);', '`define FZ_LOG(m) if (0) $display("%s\\n", m);']),
                 *lines] if own.random() < 0.5 else lines
    lines += ["  initial q = 8'h00;", '  always @(posedge clk) q <= y + K + J' + (' + fz_pkg::PK' if pkg else '') +
              (' + P' if param else '') + (own.choice([
                  " + `FZ_PICK(`ifdef A 8'd1 `else 8'd2 `endif)", f" + `FZ_SEL({own.choice(NAMES)}, 8'd1, 8'd2)"]) if pick else '') +
              ';',
              'endmodule' + (' : fz' if label else '') + end_dir, *(pkg_lines if pkg_after else []), *tail]
    files['fz.v'] = '\n'.join(lines) + '\n'
    # the header, included by some chips and some benches (with a guard)
    files['fz_h.vh'] = '\n'.join(['`ifndef H_VH', '`define H_VH', *directives(r, n=r.randint(1, 3)), '`endif']) + '\n'
    if log or own.random() < 0.4:
        step = own.choice(["`define STEP 8'd6", "`define STEP 8'd6", "`ifndef STEP\n`define STEP 8'd6\n`endif"])
        extra = [own.choice(['`timescale 1ns/1ps', '`timescale 1us/1ns'])] if own.random() < 0.3 else []
        if log and '`define FZ_LOG' not in files['fz.v']:
            extra.append(own.choice(['`define FZ_LOG(m) if (0) $display("%s", m);',
                                     '`define FZ_LOG(m) \\\n  if (0) $display("%s\\n", m);']))
        files['fz_g.vh'] = '\n'.join(['`ifndef G_VH', '`define G_VH', step, '`define G_ONLY 1', *extra, '`endif']) + '\n'
        if inside:      # read inside the module, before its first line
            at = files['fz.v'].index('\n', files['fz.v'].index('output reg [7:0] q')) + 1
            files['fz.v'] = files['fz.v'][:at] + '`include "fz_g.vh"\n' + files['fz.v'][at:]
        else:
            files['fz.v'] = '`include "fz_g.vh"\n' + files['fz.v']
    order = ['fz.v']
    if r.random() < 0.2:   # a second chip file after the first one
        files['fz2.v'] = '\n'.join(directives(r, n=r.randint(1, 3))) + '\n'
        order.append('fz2.v')
    if sub and sub_file:
        files['fz_sub.v'] = '\n'.join(sub_lines) + '\n'
        order.insert(own.choice([0, len(order)]), 'fz_sub.v')
    if own.random() < 0.15:
        files['fz.v'] = '`ifdef FZ_VENDOR\n`include "fz_vendor_missing.vh"\n`endif\n' + files['fz.v']
    if not pkg and own.random() < 0.15:
        for n in order:
            files[n] = f'`begin_keywords "{own.choice(["1364-2005", "1800-2009"])}"\n' + files[n] + '`end_keywords\n'
    if own.random() < 0.2:
        n = own.choice(order)
        files[n] = files[n].rstrip('\n')
    new_forms(random.Random(f'{seed} round 37'), files)
    text_forms(random.Random(f'{seed} round 38'), files)
    return files, order, 'fz'


def new_forms(new, files):
    """Forms of round 37, put in the chip: they add to q, or give the output `one`."""
    t, head, inside, add = files['fz.v'], [], [], []
    if new.random() < 0.3:
        head += ['`ifndef FZ_W', "`define FZ_W 8'd6", '`endif']
        inside += ['  localparam [7:0] W1 = `FZ_W;', '`undef FZ_V', f"`define FZ_V 8'd{new.choice([6, 9])}", '  localparam [7:0] W2 = `FZ_W + `FZ_V;']
        add += ['W1', 'W2']
    if new.random() < 0.3:
        head.append(new.choice(['`define FZ_ADD(a, b) ((a) + (b))', '`define FZ_ADD(a, b=8\'d2) \\\n  ((a) + (b))']))
        add.append(new.choice(["`FZ_ADD(8'd3,\n    8'd1)", "`FZ_ADD(8'd3, // note, (\n    8'd1)", "`FZ_ADD(\n  8'd3, /* a\n b */ 8'd1\n  )"]))
    if new.random() < 0.3:
        head.append('`define FZ_S(x) `"x`"')
        inside.append(f'  localparam [15:0] S1 = `FZ_S({new.choice(["ab", "a b", "`STEP"])});')
        add.append('S1[7:0]')
    if new.random() < 0.3:
        x = new.choice(NAMES)
        head += ['`define FZ_B \\k[0] ', f'`ifdef {x}', '`undef FZ_B', '`define FZ_B \\k[1] ', '`endif']
        inside.append("  wire [7:0] \\k[0] = 8'd1, \\k[1] = 8'd2;")
        add.append('`FZ_B ')
    if new.random() < 0.2:
        head.append("`define FZ_C 8'd3 // 5 \udcb5s")
    if 'package fz_pkg;' in t and new.random() < 0.6:
        head.append('`define FZ_ID (10 + `__LINE__)')
        t = t.replace('package fz_pkg;', 'package fz_pkg;\n  localparam int ID = `FZ_ID;', 1)
    if new.random() < 0.4:
        t = t.replace('output reg [7:0] q', 'output reg [7:0] q, output one', 1)
        form = new.choice(['cell', 'assign', 'comb', 'register', 'initial'])
        if form == 'cell':
            t += '\nmodule fz_one #(parameter V = 0) (output y); assign y = V; endmodule\n'
            inside.append('  fz_one #(.V(1)) o(.y(one));')
        else:
            inside += {'assign': ["  assign one = 1'b1;"], 'comb': ['  reg one_r;', "  always_comb one_r = 1'b1;", '  assign one = one_r;'],
                       'register': ['  reg one_r = 1;', '  always @(posedge clk) one_r <= d[6];', '  assign one = one_r;'],
                       'initial': ['  reg one_r;', '  initial one_r = 1;', '  always @(posedge clk) one_r <= d[6];', '  assign one = one_r;']}[form]
    at = t.index('  wire [7:0] y;\n')
    t = t[:at] + ''.join(x + '\n' for x in inside) + t[at:]
    if add:
        t = t.replace('q <= y + K + J', 'q <= y + K + J + ' + ' + '.join(add), 1)
    first = t.startswith('`begin_keywords')
    k = t.index('\n') + 1 if first else 0
    files['fz.v'] = t[:k] + ''.join(x + '\n' for x in head) + t[k:]


ATOMS = ['"ab"', '"A"', '"\\000A"', '"A\\000"', '"\\101"', '"a\\"b"', '"a // b"', '"a  b"', '"/* c */"', "8'd3", "4'hA", "24'h000000", "2'b0_1"]


def macro_text(new, depth=0):
    """A random text of a macro that is one expression: strings with escapes, numbers, `__FILE__, an input, in `{ }."""
    k = new.random()
    if depth < 3 and k < 0.5:
        return '{' + new.choice([', ', ',', ' , ']).join(macro_text(new, depth + 1) for _ in range(new.randint(1, 3))) + '}'
    return 'd' if k > 0.93 else '`__FILE__' if k > 0.86 else new.choice(ATOMS)


def text_forms(new, files):
    """Forms of round 38, put in the chip: macros with any text with strings (one expression, or a list of arguments), and
    comments for Verilator and directives in a branch or around the package."""
    t, head, inside = files['fz.v'], [], []
    if new.random() < 0.5:
        head += ['`ifndef FZ_T', '`define FZ_T ' + macro_text(new), '`endif']
        inside.append('  localparam [7:0] T1 = $bits(`FZ_T);')
        t = t.replace('q <= y + K + J', 'q <= y + K + J + T1', 1)
    if new.random() < 0.3:
        x = ', '.join(macro_text(new, 2) for _ in range(2)).replace('`__FILE__', new.choice(['`__FILE__', '`__LINE__', '7']))
        form = new.choice([(x, '("%s %s", `FZ_L)'), (f'("%s %s", {x})', '`FZ_L'), (f', {x}', '("%s %s" `FZ_L)'), (f'"%s %s", {x}', '(`FZ_L)')])
        head.append(f'`define FZ_L {form[0]}')
        inside.append(f'  always @(posedge clk) if (0) $display{form[1]};')
    comment = new.choice(['/* verilator lint_off WIDTH */', '// verilator lint_off WIDTH', '// Verilator lint_on WIDTH', '// synopsys translate_off'])
    if new.random() < 0.3:
        only = new.choice([comment, comment, '`timescale 1ns/1ps', '`default_nettype wire'])
        lines = [f'`{new.choice(["ifdef", "ifndef"])} {new.choice([*NAMES, "SYNTHESIS"])}', only, '`endif']
        (head if new.random() < 0.6 or only[0] == '`' else inside).extend(lines)
    if 'package fz_pkg;' in t and new.random() < 0.4:
        t = re.sub(r'(endpackage(?: : fz_pkg)?)', lambda m: f'{m.group(1)}{new.choice([" ", chr(10)])}{comment}', t, count=1)
    if new.random() < 0.1:
        files['fz_h.vh'] = comment + '\n' + files['fz_h.vh']
    at = t.index('  wire [7:0] y;\n')
    t = t[:at] + ''.join(x + '\n' for x in inside) + t[at:]
    k = t.index('\n') + 1 if t.startswith('`begin_keywords') else 0
    files['fz.v'] = t[:k] + ''.join(x + '\n' for x in head) + t[k:]


def bench(r, own, sub_clash, pkg, feats=()):
    """-> (before file text or None, bench text, extra Verilator options)."""
    before = None
    if r.random() < 0.6:
        b = directives(r, n=r.randint(1, 4))
        if sub_clash and r.random() < 0.5:
            b += ['module fz_sub(input [7:0] a, output [7:0] y);', "  assign y = a + 8'd64;", 'endmodule']
        if pkg and r.random() < 0.3:
            b += ['package fz_pkg;', "  localparam [7:0] PK = 8'd7;", 'endpackage']
        before = '\n'.join(b) + '\n'
    k = own.random()
    if k < 0.3:
        h = 'fz_g.vh' if 'header2' in feats and own.random() < 0.7 else 'fz_h.vh'
        x = own.choice(['STEP', 'STEP', 'STEP', 'G_ONLY', *(['FZ_LOG(m)'] if 'log' in feats else [])]) \
            if h == 'fz_g.vh' and own.random() < 0.7 else own.choice(NAMES)
        lines = [f'`include "{h}"',
                 *([f'`undef {x.partition("(")[0]}'] if own.random() < 0.7 else []),
                 *([f'`define {x} {own.choice(VALUES) if "(" not in x else ""}'] if own.random() < 0.6 else []),
                 *([own.choice(['`timescale 1ns/1ps', '`timescale 10ns/1ns'])] if own.random() < 0.3 else [])]
        before = (before or '') + '\n'.join(lines) + '\n'
    elif k < 0.4 and 'header2' in feats:
        before = (before or '') + '\n'.join(f'`define {x}' for x in own.choice([['G_VH'], ['G_VH', 'H_VH'],
                                                                               ['G_VH', 'G_ONLY 1']])) + '\n'
    if 'w' in feats and own.random() < 0.5:
        before = (before or '') + own.choice(["`define FZ_V 8'd6\n`define FZ_W `FZ_V\n", "`define FZ_W 8'd6\n", '`define FZ_W `STEP\n'])
    if 't' in feats and own.random() < 0.6:
        before = (before or '') + '`define FZ_T ' + macro_text(own) + '\n'
    top = directives(r, n=r.randint(0, 2))
    uses_pkg = pkg and r.random() < 0.5
    glitch = r.random() < 0.05
    over = r.choice(['', '', '', ' #(.P(8' + "'" + 'd3))', ' #(8' + "'" + 'd3)', ' #(.P(8' + "'" + 'd1))']) \
        if 'param' in feats else ''
    defp = 'param' in feats and not over and r.random() < 0.15
    binds = []
    if r.random() < 0.3:
        binds.append(r.choice(['  bind fz fz_mon u_mon();', *(['  bind fz_sub fz_mon u_mon();'] if 'sub' in feats else []),
                               *(['  bind fz fz_monc u_monc(.c(fz_cnt));', '  bind fz fz_monc u_monc(.c(clk));']
                                 if 'cnt' in feats else [])]))
    t = [*top, '`define FZ_STR(x) `"x`"', "localparam [7:0] PK = 8'd9;" if uses_pkg and r.random() < 0.5 else '',
         *(['module fz_mon; initial $display("mon %m"); endmodule',
            'module fz_monc(input [7:0] c); initial #12 $display("monc %m %0d", c); endmodule'] if binds else []),
         'module tb;', *(['  import fz_pkg::*;'] if uses_pkg else []),
         "  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;",
         f'  fz{over} dut(.clk(clk), .d(d), .q(q){", .one(one)" if "one" in feats else ""});', *(["  defparam dut.P = 8'd3;"] if defp else []), *binds,
         *(['  wire one; integer ones = 0;', '  always @(posedge one) begin ones = ones + 1; $display("one up %0t", $time); end',
            '  always @(dut.one) $display("one %b %0t", dut.one, $time);',
            '  initial #11 $display("ones %0d", ones);'] if 'one' in feats else []),
         '  initial begin', '    $printtimescale;',
         *(['    #5 clk = 1; #0 clk = 0; #0 clk = 1; #5 clk = 0;'] if glitch else []),   # round 29
         '    repeat (3) begin #5 clk = 1; #5 clk = 0; end', '    $display("q %h t %0t", q, $time);',
         *(['    $display("e %s %s", dut.e.name(), $typename(dut.e));'] if 'enum' in feats else []),
         *(['    $display("PK %0d", PK);'] if uses_pkg else []),
         *(['    $display("ID %0d", fz_pkg::ID);'] if 'id' in feats and own.random() < 0.7 else []),
         *(['    fz_pkg::wait3(); $display("wait3 t %0t", $time);'] if pkg and r.random() < 0.4 else []),
         *(['    $display("cnt %0d", dut.fz_cnt);'] if 'cnt' in feats and r.random() < 0.2 else []),
         *[f'    {use_of(x)}' for x in NAMES if x not in ('VERILATOR', 'SV_COV_OK')],
         '    $finish;', '  end', 'endmodule']
    opts = []
    for _ in range(r.choice([0, 0, 1, 2])):
        x = r.choice(NAMES)
        opts.append(r.choice([f'+define+{x}', f"+define+{x}=8'd7", f'-U{x}', f'+define+{x}={r.choice(NAMES)}']))
    if r.random() < 0.05:
        opts.append('--no-timing')
    if own.random() < (0.5 if 'one' in feats else 0.1):
        opts.append('--public-flat-rw')
    if over or defp:
        opts.append('-Wno-PINNOTFOUND')
    return before, '\n'.join(t) + '\n', opts


VL = [VERILATOR, '-Wno-fatal', '-Wno-lint', '-Wno-style', '--binary', '-j', '2', '--x-initial', '0',
      '--x-assign', '0', '--top-module', 'tb']


def build_run(d, name, srcs, opts, extra=()):
    o = os.path.join(d, f'obj-{name}')
    b = subprocess.run(VL + ['-Mdir', o, *opts, *srcs, *extra], capture_output=True, text=True, cwd=d)
    log = b.stdout + b.stderr
    open(os.path.join(d, f'build-{name}.log'), 'w').write(log)
    if b.returncode:
        return 'build', log
    try:
        x = subprocess.run([os.path.join(o, 'Vtb')], capture_output=True, text=True, cwd=d, timeout=60)
    except subprocess.TimeoutExpired:
        return 'run', 'timeout'
    out = x.stdout + x.stderr
    open(os.path.join(d, f'run-{name}.log'), 'w').write(out)
    shutil.rmtree(o, ignore_errors=True)
    if x.returncode:
        return 'run', out
    keep = [y for y in out.splitlines() if y and not y.startswith('-') and not y.startswith('guscio ')]
    return 'ok', '\n'.join(keep)


def one_seed(seed, genera, work, variants, lib):
    r = random.Random(seed)
    d = os.path.join(work, f's{seed}')
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    files, order, top = chip(r, seed)
    for n, t in files.items():
        open(os.path.join(d, n), 'w', errors='surrogateescape').write(t)
    g = subprocess.run([PYTHON, '-I', genera, '--top', top, '--verilog', *order, '-o', 'gen'], capture_output=True,
                       text=True, cwd=d)
    open(os.path.join(d, 'genera.log'), 'w').write(g.stdout + g.stderr)
    res = []
    everything = '\n'.join(files.values())
    sub_clash = 'fz_sub s(' in files['fz.v']
    pkg = 'package fz_pkg' in files['fz.v']
    for v in range(variants):
        feats = {f for f, s in (('param', '#(parameter [7:0] P'), ('cnt', 'fz_cnt'), ('sub', 'fz_sub s('), ('log', '`FZ_LOG('),
                                   ('w', '`FZ_W'), ('t', '`FZ_T'), ('id', '`FZ_ID;'), ('one', ', output one'), ('header2', '`include "fz_g.vh"'),
                                   ('enum', 'output fz_pkg::e_t e'))
                 if s in everything}
        before, tb, opts = bench(r, random.Random(f'{seed} bench {v}'), sub_clash, pkg, feats)
        pre = []
        if before is not None:
            open(os.path.join(d, f'before{v}.sv'), 'w').write(before)
            pre = [f'before{v}.sv']
        open(os.path.join(d, f'tb{v}.sv'), 'w').write(tb)
        open(os.path.join(d, f'opts{v}.txt'), 'w').write(' '.join(opts) + '\n')
        c, cout = build_run(d, f'chip{v}', pre + order + [f'tb{v}.sv'], opts)
        if c != 'ok':
            res.append((seed, v, 'discard', c))
            continue
        # its own errors end with exit 1 and a message; another Python error can be inside the message (round 36, MEDIUM)
        if g.returncode and ('Traceback' in g.stderr or g.returncode != 1 or 'genera.py:' not in g.stderr
                             or re.search(r'genera\.py: .*?\b(?!ErroreConversione)\w+(?:Error|Exception|Interrupt): ', g.stderr)):
            res.append((seed, v, 'GENERA_ERROR', (g.stderr.strip().splitlines() or [f'exit {g.returncode}'])[-1][:160]))
            continue
        if g.returncode:
            why = [y for y in (g.stdout + g.stderr).splitlines() if y.startswith('genera.py:')]
            own_proof = re.search('chip and wrapper differ with|the wrapper does not build alone', g.stderr)
            res.append((seed, v, 'PROOF_STOP' if own_proof else 'genera_stop', (why or ['?'])[0][:160]))
            continue
        gs = [os.path.join('gen', f'guscio_{top}.sv'), os.path.join('gen', f'guscio_{top}.cpp'),
              os.path.join(HERE, 'guscio_comune.cpp'), os.path.join(HERE, 'nomi.cpp')]
        w, wout = build_run(d, f'wrap{v}', pre + gs + [f'tb{v}.sv'], opts,
                            ['-CFLAGS', f'-I{HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}',
                             '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{lib}'])
        # a FNX_GUSCIO_FERMO name, or a bench bind or hierarchical read that finds the empty block with the name of a
        # chip's inner signal (round 30: Verilator says "Found definition of 'fz_cnt' as a GENBLOCK")
        # only in the error lines: a warning can name a wrapper module too (round 30: TIMESCALEMOD on the modules of
        # the inner names); FNX_GUSCIO also takes "Parameter not found: 'FNX_GUSCIO_PLACEHOLDER'" (a bench module
        # in the place of a placeholder in the copy of the instance tree)
        errs = '\n'.join(y for y in wout.splitlines() if y.startswith('%Error'))
        stop = re.search(r"FNX_GUSCIO\w*|Found definition of '[^']*' as a GENBLOCK but expected a variable", errs)
        if w == 'run' and re.search(r'guscio fz: ', wout):   # the wrapper stops while running, with its message
            res.append((seed, v, 'stop_run', re.search(r'guscio fz: [^\n]*', wout).group(0)[:160]))
        elif w == 'build' and 'TimeQ is less than 1' in errs:
            # Verilator 5.054 itself: a module with a `timescale finer than the precision it gives the simulation cannot
            # use $time or $fatal; the chip with a $fatal in it fails in the same way (round 33, seed 1103)
            res.append((seed, v, 'verilator_error', 'TimeQ is less than 1'))
        elif w != 'ok':
            res.append((seed, v, 'stop' if stop else 'WRONG_BUILD',
                        stop.group(0) if stop else wout.strip().splitlines()[0][:160] if wout.strip() else w))
        elif wout == cout:
            res.append((seed, v, 'same', cout.splitlines()[1] if len(cout.splitlines()) > 1 else ''))
        else:
            res.append((seed, v, 'WRONG', f'chip: {cout!r} wrapper: {wout!r}'[:400]))
    return res


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--genera', required=True)
    a.add_argument('--work', required=True)
    a.add_argument('--seeds', required=True)
    a.add_argument('--variants', type=int, default=4)
    a.add_argument('-j', type=int, default=3)
    x = a.parse_args()
    work = os.path.abspath(x.work)
    os.makedirs(work, exist_ok=True)
    lib = os.path.join(work, 'lib')
    os.makedirs(lib, exist_ok=True)
    if not os.path.exists(os.path.join(lib, 'libmotore.so')):
        sha = subprocess.run(['sha256sum', ENGINE], capture_output=True, text=True).stdout.split()[0]
        subprocess.run(['g++', '-std=c++17', '-O2', '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha}"', ENGINE, '-o',
                        os.path.join(lib, 'libmotore.so')], check=True)
    first, last = (int(y) for y in x.seeds.split(':'))
    counts = {}
    with open(os.path.join(work, 'summary.txt'), 'a') as s, \
            concurrent.futures.ThreadPoolExecutor(x.j) as ex:
        for res in ex.map(lambda k: one_seed(k, os.path.abspath(x.genera), work, x.variants, lib),
                          range(first, last + 1)):
            for seed, v, cls, note in res:
                counts[cls] = counts.get(cls, 0) + 1
                s.write(f's{seed} v{v} {cls} {note}\n')
                s.flush()
    print(' '.join(f'{k} {v}' for k, v in sorted(counts.items())))
    return 1 if not counts.get('same') or any(counts.get(k) for k in ('WRONG', 'WRONG_BUILD', 'GENERA_ERROR', 'PROOF_STOP')) else 0


if __name__ == '__main__':
    sys.exit(main())
