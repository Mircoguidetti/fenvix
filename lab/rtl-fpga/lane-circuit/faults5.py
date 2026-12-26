#!/usr/bin/env python3
"""T6 of docs/rtl-fpga/lane-circuit/PIANO.md §5: one fault at a time in the new circuit, and at least one proof of `prove5.py` has to see it.

    faults5.py [--processes 4] [--only TEXT] [--part I/N]              rc 1 if a fault gets away

For each fault: a copy of the sources with one text changed (it must be there exactly once), the libraries built from it, the proofs in a row until one fails.
The first line is the same proofs without any fault. The faults of the rest of the machine are those of `core-v4/guasti4.py`."""
import argparse
import multiprocessing.pool
import os
import shutil
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'core-v4')]
import prove5 as P  # noqa: E402
import guasti4 as G4  # noqa: E402

rtl4 = P.rtl5.rtl4
RTL4, RTL5 = os.path.join(HERE, '..', 'core-v4', 'rtl'), os.path.join(HERE, 'rtl')
N, X, M, C, R = 'fnx5_lane.sv', 'fnx5_crossing.sv', 'fnx4_macchina.sv', 'fnx4_core.sv', 'fnx4_raccolta.sv'
FAULTS = {
    # ------------------------------------------------ program of a slot
    'lengths not reset': (N, "if (rst) plen[s] <= '0;", "if (1'b0) plen[s] <= '0;"),
    'queue of the program short': (N, "(credit < 3'd4)", "(credit < 3'd1)"),
    'queue of the program long': (N, "(credit < 3'd4)", "(credit < 3'd5)"),
    'the program does not start again': (N, "pc <= pc_last ? '0 : pc + 1'b1", "pc <= pc + 1'b1"),
    'the first word does not wait for the period': (N, "(q_n != 0) && (starts || !next.first)", "(q_n != 0)"),
    'NOP one cycle longer': (N, "{next.w[50:43], next.w[38:31]} : 16'd1", "{next.w[50:43], next.w[38:31]} + 16'd1 : 16'd1"),
    'NOP of 8 bits': (N, "{next.w[50:43], next.w[38:31]} : 16'd1", "{8'd0, next.w[38:31]} : 16'd1"),
    'NOP goes on in a pause': (N, "else if (av) left", "else left"),
    'issues in a pause': (N, "{S{av}} & head_v", "head_v"),
    'loads in a pause': (N, "prep_fine || (av && head_end)", "prep_fine || head_end"),
    'program of 11 bits': (N, "im[attivo ? pc[AB-1:0] :", "im[attivo ? AB'(pc[AB-2:0]) :"),
    'host writes the program of the slot after': (N, "h_off[15:13] == 3'(s) && h_off[17:16] == 0", "h_off[15:13] == 3'(s + 1) && h_off[17:16] == 0"),
    'half 1 with 7 bits': (N, "{h_wd[7:0], low}", "{1'b0, h_wd[6:0], low}"),
    'half 0 of a word kept as half 1': (N, "h_sp == 2'd2 && !h_off[0]) low", "h_sp == 2'd2 && h_off[0]) low"),
    # ------------------------------------------------ which banks are read
    'fields: ADDC without c': (N, "5'd3, 5'd5, 5'd20: fields = 4'b0111;", "5'd3, 5'd5, 5'd20: fields = 4'b0011;"),
    'fields: LUT without d': (N, "5'd30: fields = 4'b1111;", "5'd30: fields = 4'b0111;"),
    'fields: SLICE reads b': (N, "5'd6, 5'd12, 5'd13, 5'd14, 5'd16, 5'd23, 5'd24: fields = 4'b0001;", "5'd6, 5'd12, 5'd13, 5'd14, 5'd16, 5'd23, 5'd24: fields = 4'b0011;"),
    'fields: FSHR reads c': (N, "5'd11, 5'd15, 5'd17", "5'd11, 5'd17", "5'd3, 5'd5, 5'd20:", "5'd3, 5'd5, 5'd20, 5'd15:"),
    'fields: SET reads a': (N, "default: fields = 4'b0000;", "default: fields = 4'b0001;"),
    'heads on when the engine is stopped': (N, "wire off = quiet[DP];", "wire off = 1'b0;"),
    'heads off too early': (N, "wire off = quiet[DP];", "wire off = quiet[0];"),
    'heads off after the start': (N, "(DP+1)'({quiet, 1'b1}) : '0;", "(DP+1)'({quiet, 1'b1}) : (DP+1)'({quiet, 1'b0});"),
    'bank chosen by the field a of the slot before': (N, "bank[p] <= (p == 0 && !attivo) ? h_off[11:8] : at[11:8];", "bank[p] <= (p == 0 && !attivo) ? h_off[11:8] : p == 5 ? head[0][31+8 +: 4] : at[11:8];"),
    # ------------------------------------------------ the value that is being written
    'value on its way not seen': (N, "if (same[p][w] && wv[w]) x = wd[w];", "if (1'b0) x = wd[w];"),
    'value on its way of a SEND': (N, "if (same[p][w] && wv[w]) x = wd[w];", "if (same[p][w]) x = wd[w];"),
    'value on its way: only slots 0-3': (N, "if (same[p][w] && wv[w]) x = wd[w];", "if (same[p][w] && wv[w] && w < 4) x = wd[w];"),
    'value on its way: any register of the bank': (N, "at == {4'(PB + w), prd[K][w][7:0]}", "at[11:8] == 4'(PB + w)"),
    # ------------------------------------------------ instructions
    'SET': (N, "z = {1'b0, a1[s][7:0], b1[s][7:0]};", "z = {1'b0, b1[s][7:0], a1[s][7:0]};"),
    'ADD without carry': (N, "5'd2:  z = {1'b0, a} + {1'b0, b};", "5'd2:  z = {1'b0, a + b};"),
    'ADDC without C[c]': (N, "5'd3:  z = {1'b0, a} + {1'b0, b} + 17'(c[16]);", "5'd3:  z = {1'b0, a} + {1'b0, b};"),
    'SUB borrow': (N, "5'd4:  z = {a < b, a - b};", "5'd4:  z = {a <= b, a - b};"),
    'SUBB value': (N, "a - b - 16'(c[16])};", "a - b};"),
    'SUBB borrow': (N, "({1'b0, b} + 17'(c[16]))", "{1'b0, b}"),
    'GETC': (N, "5'd6:  z = {16'd0, opnd[s*4][16]};", "5'd6:  z = {16'd0, opnd[s*4][15]};"),
    'MUL': (N, "5'd7:  z = {1'b0, m[15:0]};", "5'd7:  z = {1'b0, m[16:1]};"),
    'MULH': (N, "5'd8:  z = {1'b0, m[31:16]};", "5'd8:  z = {1'b0, m[30:15]};"),
    'AND': (N, "a & b};", "a | b};"),
    'OR': (N, "5'd10: z = {1'b0, a | b};", "5'd10: z = {1'b0, a ^ b};"),
    'XOR': (N, "5'd11: z = {1'b0, a ^ b};", "5'd11: z = {1'b0, a | b};"),
    'SHL': (N, "a << b1[s][3:0]", "a << b1[s][2:0]"),
    'SHR': (N, "5'd13: z = {1'b0, a >> b1[s][3:0]};", "5'd13: z = {1'b0, a >> b1[s][2:0]};"),
    'SRA without sign': (N, "$signed(a) >>> b1[s][3:0]", "a >> b1[s][3:0]"),
    'FSHR words swapped': (N, "{b, a} >> c1[s][3:0]", "{a, b} >> c1[s][3:0]"),
    'SLICE of 16 bits': (N, "c1[s][4] ? 16'hFFFF : ", ""),
    'SLICE mask': (N, "(16'd1 << c1[s][3:0]) - 16'd1", "(16'd1 << c1[s][3:0])"),
    'EQ': (N, "a == b};", "a != b};"),
    'SLTU': (N, "5'd18: z = {16'd0, a < b};", "5'd18: z = {16'd0, a <= b};"),
    'SLTS without sign': (N, "$signed(a) < $signed(b)", "a < b"),
    'MUX': (N, "c[0] ? a : b};", "c[1] ? a : b};"),
    'LUT inputs swapped': (N, "{opnd[s*4+3][i], c[i], b[i], a[i]}", "{opnd[s*4+3][i], b[i], c[i], a[i]}"),
    'LUT: 16 functions': (N, "tab[f0[s]];", "tab[{1'b0, f0[s][3:0]}];"),
    # ------------------------------------------------ writes, SEND, XSEND
    'a SEND writes a register too': (N, "pv[1][s] <= v1[s] && op1[s] != SEND && ", "pv[1][s] <= v1[s] && "),
    'an XSEND writes a register too': (N, "op1[s] != SEND && op1[s] != XSEND &&", "op1[s] != SEND &&"),
    'an arrival brings a carry': (N, "w  = attivo ? {1'b0, a_val[b]}", "w  = attivo ? {1'b1, a_val[b]}"),
    'number of the core: remainder too large': (N, "s_x[s] <= er1[LF][s][8] ? er[LF][s] : er1[LF][s][7:0];", "s_x[s] <= er[LF][s];"),
    'number of the core: quotient without the unit': (N, "eq1[4][s] <= dq[s][7:0] + 8'd1;", "eq1[4][s] <= dq[s][7:0];"),
    'number of the core: high part': (N, "split({1'b0, b0[s][10:6]}, 64)", "split({1'b0, b0[s][10:6]}, 0)"),
    'number of the core: high part of 2 bits': (N, "split({1'b0, b0[s][10:6]}, 64)", "split({4'b0, b0[s][7:6]}, 64)"),
    'number of the core: a stage in more': (N, "for (int e = 5; e <= LF; e++) begin eq[e][s] <= eq[e-1][s];", "for (int e = 5; e <= LF; e++) begin eq[e][s] <= eq[4][s];"),
    'XSEND only from the slots 0-3': (N, "attivo && |px[K];", "attivo && |px[K][3:0];"),
    'queue of the XSENDs: the head does not move': (N, "x_testa <= xf[x_rn[XB-1:0]];", "x_testa <= xf[x_r[XB-1:0]];"),
    'queue of the XSENDs never emptied': (N, "if (prep_inizio) begin x_w <= '0; x_r <= '0; end", "if (1'b0) begin x_w <= '0; x_r <= '0; end"),
    'queue of the XSENDs of 128': (N, "xf[x_w[XB-1:0]] <= x_val;", "xf[XB'(x_w[6:0])] <= x_val;"),
    # ------------------------------------------------ errors
    'error: the period ends inside a NOP': (N, "(av && fine && !head_end) || ", ""),
    'error: a word is missing': (N, "((q_n == 0) ? (starts || !done) : (starts && !next.first))", "((q_n == 0) ? (starts || !done) : 1'b0)"),
    'error: queue full': (N, "assign e_piena = x_we &&", "assign e_piena = 1'b0 &&"),
    'error: queue empty': (N, "assign e_secca = x_togli &&", "assign e_secca = 1'b0 &&"),
    'error: two XSENDs': (N, "assign e_two = attivo &&", "assign e_two = 1'b0 &&"),
    'error: two messages of a group for a port': (X, "two |= (m & (m - 1'b1)) != 0;", "two |= 1'b0;"),
    'error: two messages of a cluster for a port': (X, "two |= any && g_v[g][p];", "two |= 1'b0;"),
    'error: two clusters for a port': (X, "two |= any && cl_v[c][p];", "two |= 1'b0;"),
    'error: two XSENDs, only from two slots': (N, "(px[K] & (px[K] - 1'b1)) != 0;", "px[K][0] && px[K][5];"),
    'error: two slots to a core, only the last': (M, "(lane_two[n] || (", "((lane_two[n] && n == N - 1) || ("),
    'error: two slots to a core': (X, "e_two[y*NX+x] <= (m & (m - 1'b1)) != 0;", "e_two[y*NX+x] <= 1'b0;"),
    'error: torus and lane together': (M, "(lane_two[n] || (lane_v[n] && arr_v[n]))", "lane_two[n]"),
    'error: of the lane not collected': (M, "if (LANE != 0) e_tutti |= e_lane;", ""),
    'error: port not collected': (M, "e_xsend || e_port,", "e_xsend,"),
    'error: XSENDs not collected': (M, "e_xsend || e_port,", "e_port,"),
    'errors on with the engine stopped': (M, "e_first <= l_attivo ? {e_secca, e_piena, e_vuota, e_xsend || e_port, 2'b0} : '0;", "e_first <= {e_secca, e_piena, e_vuota, e_xsend || e_port, 2'b0};"),
    # ------------------------------------------------ crossings
    'cores to lane: choice in the group': (X, "p_i[p] <= {m[3] | m[2], m[3] | m[1]};", "p_i[p] <= {m[3] | m[2], m[1]};"),
    'cores to lane: 4 ports': (X, "on[i] && port[i] == 3'(p)", "on[i] && port[i][1:0] == 2'(p)"),
    'cores to lane: a group that does not send is not 0': (X, "if (!p_v[p]) g_d[g][p] <= '0; else g_d", "g_d"),
    'cores to lane: the last group of a cluster': (X, "g < (c + 1) * C; g++", "g < (c + 1) * C - 1; g++"),
    'cores to lane: one cluster': (X, "for (int c = 0; c < NC; c++) begin two", "for (int c = 0; c < 1; c++) begin two"),
    'cores to lane: a register less': (X, "a_v = w_v[SC];", "a_v = w_v[4];"),
    'lane to cores: row': (X, "w[s].v && w[s].y == 8'(y)", "w[s].v"),
    'lane to cores: column': (X, "m[s] = r_v[s] && r_x[s] == 8'(x);", "m[s] = r_v[s];"),
    'lane to cores: slot': (X, "m[7] | m[5] | m[3] | m[1]}", "m[5] | m[3] | m[1]}"),
    'lane to cores: the message one cycle before': (X, "<= r_e[c_i];", "<= r_d[c_i];"),
    'lane to cores: a register less': (X, "q[k][s] <= q[k-1][s];", "q[k][s] <= q[5][s];"),
    # ------------------------------------------------ the core and the machine
    'core: a message for the lane goes into the torus': (C, "t1 = s1_lane ? 3'd7 : 3'd4;", "t1 = 3'd4;"),
    'core: port': (C, "{8'b0, s1_rd[10:8]}", "{8'b0, s1_rd[9:8], 1'b0}"),
    'core: the lane is another number': (C, "testa[36:26] == 11'(LANE)", "testa[36:26] == 11'(LANE - 1)"),
    'machine: shortest pause of the torus': (M, "localparam int HPAUSE = LANE == 0 ? HMAX :", "localparam int HPAUSE = LANE != 0 ? HMAX :"),
    'machine: a message of the lane does not write': (M, "LANE != 0 ? (arr_v[n] || lane_v[n]) : arr_v[n]", "arr_v[n]"),
    'machine: register of the torus for the lane': (M, "(LANE != 0 && lane_v[n]) ? lane_rd[n] : arr_rd[n]", "arr_rd[n]"),
    'machine: value of the torus for the lane': (M, "(LANE != 0 && lane_v[n]) ? lane_val[n] : arr_val[n]", "arr_val[n]"),
    'machine: the engine is stopped only when all is over': (M, ".drain(stato == 2'd3 || stato == 2'd0)", ".drain(stato == 2'd0)"),
    'machine: the lane one cycle late': (M, "l_av <= av_d;", "l_av <= o_av;"),
    'machine: register 21, LF': (M, "8'(SC), 8'(LF)}", "8'(SC), 8'(LF + 1)}"),
    'machine: register 21, SC': (M, "8'(SC), 8'(LF)}", "8'(SC + 1), 8'(LF)}"),
    'machine: register 21, words': (M, "16'(LPC), 8'(SC)", "16'(LPC - 1), 8'(SC)"),
    'machine: register 21 without a lane': (M, "8'(SC), 8'(LF)} : '0;", "8'(SC), 8'(LF)} : 64'h100404;"),
    'machine: collection of periods without steps': (R, "|| n_passi == 0) begin ta", ") begin ta"),
    # ------------------------------------------------ host
    'host: writes the lane in a run': (N, "h_v && h_we && !attivo;", "h_v && h_we;"),
    'host: carry not written': (N, "(h_write && h_here);\n          wa = attivo ? a_rd[b] : h_off[7:0];\n          w  = attivo ? {1'b0, a_val[b]} : h_wd[16:0];",
                                "(h_write && h_here);\n          wa = attivo ? a_rd[b] : h_off[7:0];\n          w  = attivo ? {1'b0, a_val[b]} : {1'b0, h_wd[15:0]};"),
    'host: registers beyond the lane': (N, "h_sp == 2'd0 && h_off[17:12] == 0;\n    r1_prog", "h_sp == 2'd0;\n    r1_prog"),
    'host: program beyond the lane': (N, "h_sp == 2'd2 && h_off[17:16] == 0;\n    r1_ctl", "h_sp == 2'd2;\n    r1_ctl"),
    'host: control beyond the lane': (N, "h_off < 18'd40", "1'b1"),
    'host: halves swapped': (N, "r1_half <= h_off[0];", "r1_half <= !h_off[0];"),
    'host: length read as a function': (N, "r1_word <= h_off[5] ?", "r1_word <= 1'b0 ?"),
    'host: answer of the lane lost': (M, "if (LANE != 0) somma |= lane_h_rd;", ""),
    'host: the lane answers for another core': (M, "h_addr[30:20] == 11'(N);\n", "h_addr[30:20] >= 11'(N - 1);\n"),
    # ------------------------------------------------ only a machine with more cores than those of the proofs would show them
    'core: 8 bits of the number of the lane': (C, "testa[36:26] == 11'(LANE)", "testa[33:26] == 8'(LANE)"),
    'core: 10 bits of the number of the lane': (C, "testa[36:26] == 11'(LANE)", "testa[35:26] == 10'(LANE)"),
    'cores to lane: 40 clusters': (X, "for (int c = 0; c < NC; c++) begin two |= any && cl_v[c][p];", "for (int c = 0; c < NC && c < 40; c++) begin two |= any && cl_v[c][p];"),
    'lane to cores: 6 bits of the column': (X, "r_x[s] == 8'(x);", "r_x[s][5:0] == 6'(x);"),
    'lane to cores: 6 bits of the row': (X, "w[s].y == 8'(y)", "w[s].y[5:0] == 6'(y)"),
    'host: the lane answers for the machine': (M, "d_lane <= h_req && !rst && !h_addr[31] &&", "d_lane <= h_req && !rst &&"),
}
# Changes with no effect, each for a reason: they are not faults.
#   `s_v <= attivo ? ps[K] : 0` without `attivo`: the engine stops only when every SEND has left (the drain is longer than Lf + Sc);
#   the queue of the XSENDs emptied by `rst` in the place of `prep_inizio`: a run ends when every word has been collected, so the next one finds it empty anyway;
#   half 0 of a word written by its half 1 too: the host writes half 0 before every half 1 (head of fnx5_lane.sv), so what the half 1 leaves is never read;
#   `op1 != LLD && op1 != LST`: the loader refuses those two in the lane (CORSIA-v4.md §4)
C0, C1, C2, C3, C4 = P.CONF
# the proofs, the fastest and those that see most first
PROOFS = [(P.case_dense, (s, C0)) for s in range(6)] + [(P.case_random, (s, C0)) for s in range(6)] + [(P.case_host, (0, C0)), (P.case_one_at_a_time, (C0,))]
PROOFS += [(P.case_errors, (C0, w)) for w in P.ERRORS] + [(P.case_limits, (C0, w)) for w in ('short', 'nops', 'words')]
PROOFS += [(P.case_reset_stops_the_lane, (C0,)), (P.case_refused, (C0,)), (P.case_reload, (0, C0)), (P.case_pictures, (0, C0)), (P.case_first_read, (C0, 0)), (P.case_first_read, (C0, 1))]
PROOFS += [(P.case_after_a_lane, (s, C0, bool(s % 2))) for s in range(6)] + [(P.case_same_cycles, (0, C0))]
PROOFS += [(P.case_one_at_a_time, (C4,)), (P.case_errors, (C4, 'port, two groups')), (P.case_errors, (C4, 'port, two clusters'))]
PROOFS += [(P.case_dense, (s, C4)) for s in range(4)] + [(P.case_one_at_a_time, (C2,))] + [(P.case_dense, (s, C2)) for s in range(6)] + [(P.case_random, (s, C2)) for s in range(6)]
PROOFS += [(P.case_one_at_a_time, (C1,)), (P.case_dense, (1, C1)), (P.case_one_at_a_time, (C3,)), (P.case_dense, (3, C3)), (P.case_numbers, (18, 4, 1)), (P.case_numbers, (17, 5, 3)),
           (P.case_core_sends, (306,)), (P.case_core_sends, (2047,)), (P.case_crossings, (23, 89, 4)), (P.case_crossings, (255, 2, 5))]
PROOFS += [(P.case_random, (64, C4))] + [(P.case_errors, (C0, w, (a, b))) for w in ('core', 'two XSENDs') for a, b in ((1, 2), (3, 7), (4, 6))]
PROOFS += [(P.case_dense, (s, C0)) for s in range(6, 40)] + [(P.case_random, (s, C0)) for s in range(6, 40)]
PROOFS += [(P.case_one_at_a_time, (P.WIDE,)), (P.case_dense, (9000, P.WIDE))]


def changed(name):
    file, *pairs = FAULTS[name]
    with open(os.path.join(RTL5 if file.startswith('fnx5') else RTL4, file), encoding='utf-8') as f:
        s = f.read()
    for a, b in zip(pairs[::2], pairs[1::2]):
        if s.count(a) != 1:
            raise SystemExit(f'fault "{name}": the text to change is there {s.count(a)} times in {file}')
        s = s.replace(a, b)
    return file, s


def one(name):
    """(name, the proof that saw it or None, message, seconds): the same answer as `guasti4.uno`"""
    t0, before = time.time(), (rtl4.RTL, rtl4.motore4.CARTELLA)
    with tempfile.TemporaryDirectory(dir=os.environ.get('FNX4_TMP')) as d:
        try:
            if name:
                rtl4.RTL, rtl4.motore4.CARTELLA = os.path.join(d, 'rtl'), os.path.join(d, 'built')
                shutil.copytree(RTL4, rtl4.RTL)
                for x in os.listdir(RTL5):
                    shutil.copy(os.path.join(RTL5, x), rtl4.RTL)
                file, text = changed(name)
                with open(os.path.join(rtl4.RTL, file), 'w', encoding='utf-8') as f:
                    f.write(text)
            rtl4._LIB.clear()
            P.CHECK = P.P4.VALIDA = name is None                # once is enough: the programs are the same for every fault
            for f, arg in PROOFS:
                try:
                    f(*arg)
                except (rtl4.DifferenzaRTL, AssertionError, P.C4.NonAdatto, P.V5.Errore) as e:
                    return name, f'{f.__name__} {arg}', str(e)[:200], time.time() - t0
            return name, None, '', time.time() - t0
        finally:
            rtl4.RTL, rtl4.motore4.CARTELLA = before


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--only', default='')
    a.add_argument('--part', default='1/1', help='I/N: the I-th of N parts of the list')
    a = a.parse_args()
    part, parts = map(int, a.part.split('/'))
    names = [n for n in FAULTS if a.only in n][part - 1::parts]
    for n in names:
        changed(n)
    G4.uno = one                                                # `a_parte` runs it in a process of its own: a broken circuit may kill it
    t0, away = time.time(), []
    with multiprocessing.pool.ThreadPool(a.processes) as pool:
        for n, who, text, t in pool.imap_unordered(G4.a_parte, [None] + names):
            if n is None:
                if who or text:
                    raise SystemExit(f'without faults the proofs do not pass: {who}: {text}')
                print(f'without faults: {len(PROOFS)} proofs pass ({t:.0f} s)', flush=True)
            elif who:
                print(f'seen {n}: {who}: {text}  ({t:.0f} s)', flush=True)
            else:
                away.append(n)
                print(f'NOT SEEN {n} ({t:.0f} s) {text}', flush=True)
    print(f'{len(names) - len(away)} faults seen of {len(names)}, {time.time() - t0:.0f} s; not seen: {away}')
    sys.exit(bool(away))


if __name__ == '__main__':
    main()
