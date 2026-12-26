#!/usr/bin/env python3
"""One fault at a time in the files of the CL: at least one test must notice.   run_faults.py [--processes 2] [--part K/N] [--save] [number | group ...]
Each fault: a copy of the real file, one text changed (it must be there exactly once), and `run_tests.py --quick` on the listed tests until one fails.
A signal driven twice goes unseen by Verilator: that fault is in space.py. A fault counts as seen only if the test says what the circuit did wrong
(PROOF): a copy that does not build, or a bench that does not start, is not a fault seen. The same tests run on a copy with nothing changed, and must
pass. --save writes results/faults.txt."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
import make_rtl  # noqa: E402

M, B, T, K, V, S = 'fnx4_per_cl.sv', 'fnx4_cl.sv', 'fnx_cl_f2.sv', 'fnx4_core.sv', 'fnx4_macchina.sv', make_rtl.SIZES
PROGRAMS = 'mirror:0 crowded:0 held:0 held:8 circuits full:0 full:8'
WAIT = {'tx_pronto': 'held:0 held:8', 'cr_pronto': 'dense:21 starts:2'}        # where the exchange really makes the machine wait
FAULTS = []                                                          # (group, file, tests, old text, new text, what it is)
FROM_EXCHANGE = ('tx_pronto', 'cr_pronto', 'rx_v', 'rx_lotto', 'rx_corsa', 'rx_k', 'rx_riga', 'rx_ultima', 'rx_d', 'cred_v', 'cred_lotto')
# the 22 wires of the exchange, cut at each of the three levels
for path in (M, B, T):
    for x in make_rtl.EXCHANGE_NAMES:
        if x.endswith('pronto'):
            FAULTS.append(('wires', path, WAIT[x], f'.{x}({x})', f".{x}(1'b1)", f'{x} always 1'))
        FAULTS.append(('wires', path, PROGRAMS, f'.{x}({x})', f".{x}({chr(39) + '0' if x in FROM_EXCHANGE else ''})", f'{x} cut'))
# a size that stops at one of the three levels. NLOT goes to the crossing too, in the top, as the last one of its list: hence the comma
for path in (M, B, T):
    FAULTS += [('sizes', path, 'sizes:0', f'.{x}({x})' + ',' * (x == 'NLOT'), f'.{x}({{}})'.format(dict(DP=4, DT=2, CP=256, XF=512, CN=8, NLOT=64, NAG=256, NRAC=4096, NCON=4096, NRIGHE=1024, P=4096)[x]) + ',' * (x == 'NLOT'), f'{x} not passed')
               for x in ('DP', 'DT', *make_rtl.LIMITS)]
# two sizes exchanged, in the top
for a, b in (('CP', 'NAG'), ('NRAC', 'P'), ('XF', 'NCON')):
    FAULTS.append(('sizes', T, 'sizes', f'.{a}({a})', f'.{a}({b})', f'{b} in the place of {a}'))
FAULTS += [('large', T, 'large:0', a, b, 'another default') for a, b in (('int CN = 8', 'int CN = 4'), ('int DT = 2', 'int DT = 3'), ('int P = 4096', 'int P = 2048'),
                                                                                      ("MEM_MASK = `FNX4_MEM_MASK", "MEM_MASK = `FNX4_MEM_MASK ^ (2048'd1 << 63)"))]
# the four sizes that a synthesis chooses: the test reads them from the machine built with the values of the file, and nothing else
FAULTS += [('large', S, 'large:0', f'`define FNX4_{a} {b}\n', f'`define FNX4_{a} {c}\n', f'another {a}') for a, b, c in (('NX', 8, 7), ('NY', 8, 7), ('W', 16384, 8192), ('MEM_MASK', "{2048{1'b1}}", "{2048{1'b1}} ^ 2048'd1"))]
FAULTS += [
    ('machine', M, 'port mirror:0', 'wire         v_req = n_req && !rst;', 'wire         v_req = n_req;', 'a request on the way when the reset comes is not dropped'),
    ('machine', M, 'port', 'n_req <= h_req && !rst;', 'n_req <= h_req;', 'a request in the reset is not dropped'),
    ('machine', M, 'port', 'm_rst <= rst;', "m_rst <= 1'b0;", 'the machine is never reset'),
    ('machine', M, 'port', '.HR(1)', '.HR(0)', 'the answer one cycle early'),
    ('machine', M, 'sizes:0', '.SENZA_MEM(~MEM_MASK)', '.SENZA_MEM(MEM_MASK)', 'mask of the memories upside down'),
    ('machine', M, 'port', 'n_wd <= h_wd;', 'n_wd <= {h_wd[31:0], h_wd[63:32]};', 'halves of a word exchanged'),
    ('machine', M, 'port mirror:0', 'always_ff @(posedge clk) begin\n    m_rst <= rst;', 'logic m_rst0;\n  always_ff @(posedge clk) begin\n    m_rst0 <= rst; m_rst <= m_rst0;', 'the reset one cycle later'),
    # the registers of the host port in the machine (HR = 1): only the tests of the CL have them. They were in core-v4-shell/guasti_cl4.py
    ('host port', V, 'port mirror:0', "d_core <= rst ? '0 : va_core;", "d_core <= rst ? '0 : {va_core[N-2:0], va_core[N-1]};", 'a request to the next core'),
    ('host port', V, 'port mirror:0', "r_rd <= r_letto ? k_rd : '0;", 'r_rd <= k_rd;', 'every core answers'),
    ('host port', V, 'port mirror:0', 'r_letto <= r_req;', 'r_letto <= d_core[n];', 'the answer of a core taken one cycle early'),
    ('host port', V, 'port mirror:0', 'b_reg <= a_reg;', "b_reg <= q_macch ? q_reg : '0;", 'the registers one cycle early'),
    ('host port', V, 'port mirror:0', "a_reg <= q_macch ? q_reg : '0;", 'a_reg <= q_reg;', 'the registers read together with a core'),
    ('host port', V, 'port mirror:0', 'r_avvio <= d_avvio && !rst;', 'r_avvio <= va_avvio && !rst;', 'the start one cycle before its data'),
    ('host port', V, 'port mirror:0 crashes', 'r_rst == 0 ? e_tutti', "1'b1 ? e_tutti", 'errors of the cores right after the reset'),
    ('host port', V, 'port mirror:0', 'for (int y = 0; y < NY; y++) somma', 'for (int y = 1; y < NY; y++) somma', 'a row of cores that never answers'),
    # register 0x30 and bit 4 of 0x08
    ('reset', B, 'reset', '.rst(rst || rst_core), ', '.rst(rst), ', 'register 0x30 does nothing'),
    ('reset', B, 'full:8', '.rst(rst || rst_core), ', '.rst(rst), ', 'register 0x30 does nothing, seen by the full exchange'),
    ('reset', B, 'reset', '.rst(rst || rst_core), ', '.rst(rst_core), ', "the shell's reset does not reach the machine"),
    ('reset', B, 'reset', "ar_ok <= 1'b0; rst_core <= 1'b0;", "ar_ok <= 1'b0; rst_core <= 1'b1;", 'cores in reset after the reset of the shell'),
    ('reset', B, 'reset', "ar_ok <= 1'b0; rst_core <= 1'b0;", "ar_ok <= 1'b0;", '0x30 not cleared by the reset of the shell'),
    ('reset', B, 'reset', 'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', 'OCL_RST_CORE[5:0]: rst_core <= |w_d;', 'the other bits of 0x30 count'),
    ('reset', B, 'reset', 'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', "OCL_RST_CORE[5:0]: if (w_d[0]) rst_core <= 1'b1;", '0x30 cannot be written 0'),
    ('reset', B, 'reset', "o_rdata <= {31'b0, rst_core};", "o_rdata <= '0;", '0x30 reads 0'),
    ('reset', B, 'reset', "OCL_RST_CORE = 32'h30", "OCL_RST_CORE = 32'h34", 'register in another place'),
    ('reset', B, 'bridge', "OCL_RST_CORE = 32'h30", "OCL_RST_CORE = 32'h2C", 'register where the tests of today want 0'),
    ('reset', B, 'reset', "o_rdata <= {27'b0, err};", "o_rdata <= {28'b0, err[3:0]};", 'bit 4 of 0x08 not read'),
    ('reset', B, 'reset', 'err_spegni = w_d[4:0];', "err_spegni = {1'b0, w_d[3:0]};", 'bit 4 cannot be cleared'),
    ('reset', B, 'reset', 'err_spegni = w_d[4:0];', 'err_spegni = {w_d[3], w_d[3:0]};', 'bit 4 cleared together with bit 3'),
    ('reset', B, 'reset', 'wire         h_tocca = h_req && (h_we || !h_addr[31]);', 'wire         h_tocca = h_req && h_we;', 'lost reads of a core not counted'),
    ('reset', B, 'reset', 'wire         h_tocca = h_req && (h_we || !h_addr[31]);', 'wire         h_tocca = h_req && !h_addr[31];', 'lost writes of the machine registers not counted'),
    ('reset', B, 'reset', 'wire         h_tocca = h_req && (h_we || !h_addr[31]);', 'wire         h_tocca = h_req;', 'reads of the status count as lost'),
    ('reset', B, 'reset', "if (rst_core && h_tocca) err_set[4] = 1'b1;", '', 'requests during the reset not counted'),
    ('reset', B, 'reset', '(h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)', '(h_in_viaggio != 0 || p_scrittura_in_corso)', 'the request of the same cycle not counted'),
    ('reset', B, 'reset', '(h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)', '(h_tocca || p_scrittura_in_corso)', 'requests on their way not counted'),
    ('reset', B, 'reset', '(h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)', '(h_tocca || h_in_viaggio[RIT-2:1] != 0 || p_scrittura_in_corso)', 'the last registers of the way not counted'),
    ('reset', B, 'reset', '(h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)', '(h_tocca || h_in_viaggio != 0)', 'an open PCIS write not counted'),
    ('reset', B, 'reset', '&& aw_a == OCL_RST_CORE[5:0] && w_d[0];', '&& aw_a == OCL_RST_CORE[5:0];', 'writing 0 counts as a reset'),
    ('reset', B, 'reset', 'if (parola_scritta) parole', "if (rst_core) parole <= '0; else if (parola_scritta) parole", '0x30 clears the count of the words'),
    ('reset', B, 'reset', 'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', "OCL_RST_CORE[5:0]: begin rst_core <= w_d[0]; ind_addr <= '0; ind_wlo <= '0; end", '0x30 clears the registers of the indirect access'),
    ('reset', B, 'reset', 'err <= (err & ~err_spegni) | err_set;', "err <= (err & ~err_spegni & {1'b1, {4{!rst_core}}}) | err_set;", '0x30 clears the other errors'),
    # the top
    ('top', T, PROGRAMS + ' crashes', '.rst_n(rst_n_qq), .rx_pronto', ".rst_n(1'b1), .rx_pronto", 'the exchange is never reset'),
    ('top', T, PROGRAMS, ".rx_pronto(x_rx_pronto)", ".rx_pronto(1'b0)", 'the exchange thinks that the machine takes nothing'),
    ('top', T, 'lint', 'logic [7:0]   tx_a, tx_riga', 'logic [6:0]   tx_a, tx_riga', 'a wire too narrow'),
]
for x, new in (('awaddr', "'0"), ('awvalid', "1'b0"), ('wdata', "'0"), ('wvalid', "1'b0"), ('araddr', "'0"), ('arvalid', "1'b0"), ('awready', ''), ('wready', ''), ('bvalid', ''), ('arready', ''), ('rdata', ''), ('rvalid', ''),
               ('bresp', ''), ('rresp', ''), ('bready', "1'b1"), ('rready', "1'b1")):
    FAULTS.append(('ocl', T, 'mirror:0 commands', f'.ocl_{x}(ocl_{x})', f'.ocl_{x}({new})', f'ocl_{x} {"always 1" if x in ("bready", "rready") else "cut"} between exchange and bridge'))

FAULTS += [('core', K, 'model pair', a, b, c) for a, b, c in (
    ("if (m_we && m_wa < 16'(W) && m_wa[1:0] == 2'(q))", "if (m_we && m_wa < 16'(W))", 'a write fills the whole row'),
    ("m_wa < 16'(W) && m_wa[1:0]", 'm_wa[1:0]', 'a write beyond the memory is not dropped'),
    ('mem[m_wa[2 +: RB]]', 'mem[m_wa[1 +: RB]]', 'the row of a write moved by one bit'),
    ('mem[m_ra[2 +: RB]]', 'mem[m_ra[1 +: RB]]', 'the row of a read moved by one bit'),
    ('mem[m_ra[2 +: RB]]', 'mem[m_wa[2 +: RB]]', 'read where it writes'),
    ('[16*q +: 16] <= m_wd', '[16*(3-q) +: 16] <= m_wd', 'quarters upside down in the writes'),
    ('mem_quarto <= m_ra[1:0]', 'mem_quarto <= m_wa[1:0]', 'the quarter of the write in place of the one of the read'),
    ('mem_riga[16*mem_quarto +: 16]', 'mem_riga[16*m_ra[1:0] +: 16]', 'the quarter not kept until the row arrives'),
    ("mem_oltre <= m_ra >= 16'(W)", "mem_oltre <= m_ra > 16'(W)", 'the first word beyond the memory is not 0'),
    ("mem_oltre <= m_ra >= 16'(W)", "mem_oltre <= 1'b0", 'beyond the memory it does not read 0'),
    ('RIGHE = (W + 3) / 4', 'RIGHE = W / 4', 'the last row missing when W is not a multiple of 4'),
    ("mem_q = mem_oltre ? 16'd0 : mem_riga", "mem_q = mem_oltre ? 16'd1 : mem_riga", 'something else than 0 beyond the memory'))]
# the queue of the XSENDs, now in LUTs: the comparison with the core of E2 must see it
FAULTS += [('queue', K, 'pair-e2', a, b, c) for a, b, c in (
    ('x_testa <= xf[x_rn[XB-1:0]]', 'x_testa <= xf[x_r[XB-1:0]]', 'the head of the queue one cycle late'),
    ('xf[x_w[XB-1:0]] <= vu[15:0]', 'xf[x_w[XB-1:0]] <= {vu[15:1], vu[16]}', 'one bit of the value wrong in the queue'),
    ('xf[x_w[XB-1:0]] <= vu[15:0]', 'xf[{1\'b0, x_w[XB-2:0]}] <= vu[15:0]', 'only half of the queue'))]
# the same queue with 256 places next to the one of K1 with 512, and a mailbox that is not the one of K1
FAULTS += [('short queue', K, 'pair-k1-256', a, b, c) for a, b, c in (
    ('x_testa <= xf[x_rn[XB-1:0]]', 'x_testa <= xf[x_r[XB-1:0]]', 'the head of the queue one cycle late, 256 places'),
    ('xf[x_w[XB-1:0]] <= vu[15:0]', 'xf[{1\'b0, x_w[XB-2:0]}] <= vu[15:0]', 'only half of the queue, 256 places'),
    ("e_piena = x_we && (x_w - x_r) == (XB+1)'(XF)", "e_piena = x_we && (x_w - x_r) >= (XB+1)'(XF / 2)", 'the queue full at half'),
    ("e_piena = x_we && (x_w - x_r) == (XB+1)'(XF)", "e_piena = 1'b0", 'the full queue is not seen'))]
FAULTS += [('mailbox', K, 'pair-k1', a, b, c) for a, b, c in (
    ('cas_q <= cas[k_ra]', 'cas_q <= k_we && k_wa == k_ra ? (attivo ? cw_d : h_wd[15:0]) : cas[k_ra]', 'the mailbox gives the value written in that cycle'),
    ('{s1_imm[5 +: CB-1], s1_par}', '{s1_imm[5 +: CB-1], !s1_par}', 'the other copy of the mailbox'),
    ('cas[k_wa] <= attivo ? cw_d', 'cas[k_wa] <= attivo ? arr_val', 'the mailbox takes the message in place of the lot'))]
# the form of mailbox and queue, lost at each level: a simulation does the same, only the circuit that the tool reads tells it
FAULTS += [('form', path, 'form', a, b, c) for path, a, b, c in (
    (T, 'XF = `FNX4_XF', 'XF = 512', 'the top does not look at the length of the queue'), (T, 'CAS_STYLE = `FNX4_CAS_STYLE', 'CAS_STYLE = "block"', 'the top does not look at the place of the mailbox'),
    *((p, '.CAS_STYLE(CAS_STYLE)', '.CAS_STYLE()', f'the place of the mailbox stops in {p}') for p in (T, B, M, V)),
    (K, '(* ram_style = CAS_STYLE *) ', '', 'the mailbox goes where the tool wants'), (K, '(* ram_style = CAS_STYLE *)', '(* ram_style = "distributed" *)', 'the mailbox always in LUTs'))]
# the memories that a synthesis will ask for: 32,768 words, in some cores only
FAULTS += [('wide', K, 'wide-memory:0', 'RIGHE = (W + 3) / 4', 'RIGHE = W > 16384 ? 4096 : (W + 3) / 4', 'only 16,384 words, one URAM'),
           ('wide', M, 'wide-memory:0', '.SENZA_MEM(~MEM_MASK)', '.SENZA_MEM(~(MEM_MASK >> 1))', 'the memories one core away')]
# no fault at all: the circuit does the same, and here is why. They must go unseen
SAME = {**{f'ocl_{x} always 1 between exchange and bridge': 'the exchange has it high whenever it waits for an answer (exchange_ocl_tap.sv)' for x in ('bready', 'rready')},
        'a request in the reset is not dropped': 'the machine is in reset too when it gets there (m_rst), and drops it (fnx4_macchina.sv, d_req)',
        'the request of the same cycle not counted': 'a PCIS read asks for the 8 words of a beat in a row (p_chiede): the next one comes with the cores in reset, and counts'}
# what a test says when the circuit ran and did something wrong; for the tests not listed, those of bench/cl_cores.py, the last one
PROOF = {'form': r'WRONG form: asked', 'lint': r'%Warning-\w+: \S*/rtl/\w+\.sv:\d+', 'bridge': r'AssertionError|ERRORE|ERROR at', 'reset': r'ERROR at cycle \d+: ', 'port': r'ERRORE al ciclo \d+: ',
         **dict.fromkeys(('model', 'pair', 'pair-e2', 'pair-k1', 'pair-k1-256', 'random'), r'\([1-9]\d* because the circuit differs\)'), 'other': r' \d+: (Difference|NonAdatto|AssertionError): '}

SLOW = ('cr_pronto always 1', 'fnxs_send.sv', 'assign cr_pronto = !c0_v && !clear;', """logic [3:0] cr_rest;
  always_ff @(posedge clk) if (clear) cr_rest <= '0; else if (cr_v && cr_pronto) cr_rest <= 4'd12; else if (cr_rest != 0) cr_rest <= cr_rest - 4'd1;
  assign cr_pronto = !c0_v && !clear && cr_rest == 0;""")      # (fault, file, text, new text): an exchange that takes the credits slowly, without which this fault is almost never seen


def one(n, build, fault=None):
    group, path, tests, old, new, name = fault or FAULTS[n]
    d = os.path.join(build, str(n))
    rtl = os.path.join(d, 'rtl')
    os.makedirs(rtl)
    p = os.path.join(rtl, path)
    text = open(make_rtl.file(path), encoding='utf-8').read()
    if text.count(old) != 1:
        return False, f'the text to change is there {text.count(old)} times'
    with open(p, 'w', encoding='utf-8') as f:
        f.write(text.replace(old, new))
    said = 'every test passes'
    if name == SLOW[0]:
        slow = open(make_rtl.file(SLOW[1]), encoding='utf-8').read()
        if slow.count(SLOW[2]) != 1:
            return False, f'the text to change in {SLOW[1]} is there {slow.count(SLOW[2])} times'
        with open(os.path.join(rtl, SLOW[1]), 'w', encoding='utf-8') as f:
            f.write(slow.replace(SLOW[2], SLOW[3]))
        if fault is None:                                            # first without the fault
            good, text = one(n, os.path.join(build, 'slow'), (group, path, tests, 'endmodule', 'endmodule', name))
            if text != 'every test passes':
                return False, 'with the slow exchange alone: ' + text
    for test in tests.split():
        cmd = [sys.executable, os.path.join(HERE, 'run_tests.py'), '--quick', '--processes', '2', test]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, env=dict(os.environ, XCL_RTL=rtl, XCL_BUILD=os.path.join(d, 'build')), timeout=1500)
        except subprocess.TimeoutExpired:
            return False, f'{test} never ends'
        if r.returncode:
            first = next((x for x in r.stdout.splitlines() if x.startswith('WRONG')), '')
            if not re.search(PROOF.get(test, PROOF['other']), first) or re.search(r'%Error|does not build|error:', first + r.stderr):
                return False, 'it does not build, or the test does not start: ' + (first + r.stderr)[-500:]
            shutil.rmtree(d, ignore_errors=True)
            return True, re.sub(r'\s+', ' ', first)[6:230]
    shutil.rmtree(d, ignore_errors=True)
    return False, said


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--part', default='0/1')
    a.add_argument('--save', action='store_true')
    a.add_argument('which', nargs='*')
    a = a.parse_args()
    k, n = (int(x) for x in a.part.split('/'))
    which = [i for i, f in enumerate(FAULTS) if not a.which or f[0] in a.which or str(i) in a.which][k::n]
    unknown = set(a.which) - {f[0] for f in FAULTS} - {str(i) for i in range(len(FAULTS))}
    if unknown or not which:
        sys.exit(f'no fault to try: {" ".join(sorted(unknown)) or a.part}')
    lines, seen, t0 = [], 0, time.time()
    bad = make_rtl.check()
    if bad:
        sys.exit('\n'.join(bad))
    with tempfile.TemporaryDirectory(prefix='cl-v4-faults-') as build, concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        tests = ' '.join(dict.fromkeys(t for i in which for t in FAULTS[i][2].split()))
        same = pool.submit(one, 'same', build, ('', K, tests, 'endmodule', 'endmodule', ''))
        for i, (ok, text) in zip(which, pool.map(lambda i: one(i, build), which)):
            if FAULTS[i][5] in SAME:
                ok, text = text == 'every test passes', 'it changes nothing: ' + SAME[FAULTS[i][5]]
            seen += ok
            lines.append(f'{"seen  " if ok else "UNSEEN"} {i:3} {FAULTS[i][0]}, {FAULTS[i][1]}, {FAULTS[i][5]}: {text}')
            print(lines[-1], flush=True)
        text = same.result()[1]
    clean = text == 'every test passes'
    lines.append(f'{"ok    " if clean else "WRONG "} nothing changed, tests {tests}: {text}')
    print(lines[-1])
    lines.append(f'{seen} faults as they should be of {len(which)}, part {a.part}, {time.time() - t0:.0f} s')
    print(lines[-1])
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'faults.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(seen != len(which) or not clean)


if __name__ == '__main__':
    main()
