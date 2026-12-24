#!/usr/bin/env python3
"""One fault at a time in the RTL or in the host part: at least one test must notice.
Usage: faults.py [--processes 4] [number ...]      writes results/faults.txt (only if it does them all)
Each fault: a copy of the sources, one line changed (it must be there exactly once), the bench built again, the tests until one fails."""
import argparse
import concurrent.futures
import os
import shutil
import subprocess
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
M, R, S, HO = 'rtl/fnxs_send.sv', 'rtl/fnxs_receive.sv', 'rtl/fnxs_exchange.sv', 'host/fnxs_host.h'
G = [
    # the sender: lots that leave the machine
    (M, "i_line != 8'd255 && (midway", "(midway", 'a lot of 256 lines goes through'),
    (M, "i_a == l_a && ", "", 'destination that changes in the middle of a lot'),
    (M, "i_lot == l_lot && ", "", 'lot number that changes halfway'),
    (M, "i_run == l_run && ", "", 'run that changes halfway'),
    (M, " && i_k == l_k", "", 'k that changes halfway'),
    (M, ": i_line == 8'd0);", ": 1'b1);", 'a lot that does not start from line 0'),
    (M, "end else w <= w0; ", "end ", 'the lines of a discarded lot stay in the buffer'),
    (M, "        if (i_last) w0 <= w + 1'b1;\n", "", 'start of the lot not updated'),
    (M, "discard <= !i_last && (discard ||", "discard <= !i_last && (", 'a wrong lot starts again halfway'),
    (M, "(BB+1)'((1 << BB) - 4)", "(BB+1)'(1 << BB)", 'outgoing buffer without margin'),
    (M, "(LD+1)'((1 << LD) - 6)", "(LD+1)'(1 << LD)", 'queue of the lots without margin'),
    (M, "assign self_v = i_v && i_self && !discard && i_right;", "assign self_v = i_v && i_self;", 'a wrong line for itself goes through'),
    (M, "i_self || (i_p != 4'd9 && active[i_p])", "i_self || i_p != 4'd9", 'lines for a participant that is off'),
    (M, "c0_p != 4'd9 && active[c0_p];", "c0_p != 4'd9;", 'credits for a participant that is off'),
    # CRC and header
    (M, "y2_first ? 32'hFFFF_FFFF : y3_s", "y3_s", 'CRC that does not start again at each lot'),
    (M, "i_line + 8'd1, w0[BB-1:0]}", "i_line, w0[BB-1:0]}", 'one line less in the header'),
    (M, "z1_s <= t_data ? t_s : 32'hFFFF_FFFF;", "z1_s <= t_s;", 'CRC of the messages of credits alone'),
    (M, "z3_c <= ~(", "z3_c <= (", 'CRC without inversion'),
    # credits
    (M, "cr_n[c0_p] != 5'd16 && ", "", 'one credit more than 16'),
    (M, "!(take && t_p == c0_p)", "1'b1", 'credit that arrives while the header takes them'),
    (M, "(cr_age[p] >= credit_wait || cr_n[p] == 5'd16)", "cr_n[p] == 5'd16", 'the credits alone never leave'),
    (M, "5'(g) < cr_n[t_p] ? m[t_p] : 16'd0", "m[t_p]", 'old credits in the free places of the header'),
    # messages and room
    (M, "t_full = t_used + 24'(t_lines) >", "t_full = t_used >", 'message without room in the ring'),
    (M, "4'(m_occ) + 4'(z_n) < 4'(1 << LM)", "4'(m_occ) + 4'(z_n) <= 4'(1 << LM)", 'one header too many in the queue'),
    (M, "tail[t_p] <= tail[t_p] + 24'(t_lines);", "tail[t_p] <= tail[t_p] + 24'(t_n);", 'position that advances by one line less'),
    # bells and addresses
    (M, "      if (repeat_timer == '1) search <= 1'b1;\n", "", 'bells never repeated'),
    (M, "if (active[rr_again]) begin", "begin", 'bells repeated also to who is not there'),
    (M, "(24'd1 << ring_a) >> 2;", "(24'd1 << ring_a) << 1;", '`head` given back only with the repetition'),
    (M, "to_ring[e_p] <= 1'b1;", "", 'message without a bell right after'),
    (M, "m_awaddr <= e_base | {58'd0, me, 3'd0};", "m_awaddr <= e_base;", 'address of the bell aligned to 64 bytes'),
    (M, "s_bell ? 64'hFF << {me, 3'd0} : '1", "'1", 'the bell covers those of the others'),
    (M, "wire [6:0]    al_4k = 7'd64 - {1'b0, e_pos[5:0]};", "wire [6:0]    al_4k = 7'd64;", 'write burst across 4 KB'),
    (M, "+ BB'(e_len) - BB'(e_first);", "+ BB'(e_len);", 'second burst with the lines moved'),
    (M, "tail_told[e_p] <= e_pos + 24'(e_len);", "tail_told[e_p] <= e_pos + 24'(e_len) + 24'd1;", 'bell with one line too many'),
    (M, "f_occ < (LF+1)'(1 << LF)", "f_occ < (LF+1)'((1 << LF) + 2)", 'queue of the bursts that overflows'),
    (M, "wire           moves = !m_wvalid || m_wready;", "wire           moves = 1'b1;", 'W changes while it waits'),
    (M, "m_wvalid <= s_v; m_wlast <= s_last;", "m_wvalid <= s_v; m_wlast <= g_last;", 'WLAST out of place'),
    (M, "!s_v && !m_wvalid && outstanding == 0;", "!s_v && !m_wvalid;", '`stopped` before the confirmations'),
    (M, "!m_awvalid && fw == fr && !g_v", "1'b1", '`stopped` with writes halfway'),
    (M, "e_bresp <= m_bvalid && m_bresp != 2'd0;", "e_bresp <= 1'b0;", 'BRESP ignored'),
    (M, " && to_ring == 0 && head_behind == 0;", ";", '`idle` with a bell still to ring'),
    (M, "&& !c0_v && cr_any == 0", "", '`idle` with credits still to send'),
    (M, "g_v <= fw != fr;", "g_v <= fw != fr && !m_awvalid;", 'the data waits for the shell to take its address'),
    (M, " && 32'(outstanding) + 32'(m_awvalid) < MAX_WRITES;", ";", 'writes in flight without a limit'),
    (M, "n_full <= !clear && no_room;", "n_full <= !clear && ps == P_DECIDE && t_data && t_full;", 'register 23: one cycle out of four'),
    (M, "            n_bell <= 1'b1;\n", "", 'register 19 always 0'),
    (M, "cr_age[p] >= credit_wait ||", "cr_age[p] >= 16'd64 ||", 'wait of register 7 ignored'),
    (M, "          turn <= !turn && dw != dr; ", "          turn <= 1'b0; ", 'the credits alone leave only when there are no lots'),
    (M, "if (repeat_timer == '1) search", "if (repeat_timer[7:0] == '1) search", 'bells repeated every 256 cycles and not 512'),
    (M, "(24'd1 << ring_a) >> 2;", "(24'd1 << ring_a) >> 1;", '`head` given back at half a ring and not at a quarter'),
    (M, ": hf[g_c[LM-1:0]];", ": hf[hr[LM-1:0]];", 'turned off with messages in the queue: header of another one'),
    (M, "rr_credits <= t_p == 4'd8 ? 4'd0 : t_p + 4'd1;", "rr_credits <= 4'd0;", 'the credits for who has no room stop the others'),
    (M, "!tx_v && !i_v && !midway &&", "!tx_v && !i_v &&", '`idle` in the middle of a lot'),
    (M, "if (rst) begin m_awvalid <= 1'b0; fw", "if (rst) begin fw", 'a register of the bus without `rst`'),
    # the receiver: answers and checks
    (R, " && r1_d[31:16] == session && ", " && ", 'session of the header not checked'),
    (R, " && r1_d[143:136] <= 8'd16;", ";", 'more than 16 credits in a header'),
    (R, "r1_d[63:56] == r1_from", "1'b1", 'sender not checked'),
    (R, "r1_d[15:0] == 16'h5846", "1'b1", 'magic not checked'),
    (R, "r1_d[55:32] == t_pos[r1_t] + 24'(r1_i)", "1'b1", 'position not checked: a message of the lap before is good'),
    (R, "t_pos[r1_t] + 24'(r1_i)", "t_pos[r1_t]", 'right position only for the first line of a read'),
    (R, "crc_advance(m_s) == m_u;", "1'b1;", 'CRC not checked'),
    (R, " || 16'(k_n) + 16'd1 > k_rest;", ";", 'message longer than the span'),
    (R, "t_done[q_t] > q_i;", "t_done[q_t] >= q_i;", 'line looked at before it arrives'),
    (R, "t_done[q_t] > q_i;", "(t_done[q_t] > q_i || q_ep != ep_now[q_p]);", 'room freed without waiting for the old answer'),
    (R, "free_places >= (BB+1)'(c_len);", "free_places != 0;", 'read without room in the buffer'),
    (R, "&& id_v && free_places", "&& free_places", 'read with an ID still in flight'),
    (R, "wire           k_old = k_ep != ep_now[k_p];", "wire           k_old = 1'b0;", 'reads of the old generation taken as good'),
    (R, "req[c_p] <= head_from[c_p]; cs", "cs", 'after a fault it does not go back'),
    (R, "if (ep_req[c_p] != ep_now[c_p]) cs <= C_CHOOSE; ", "if (1'b0) cs <= C_CHOOSE; ", 'old span never abandoned'),
    (R, "cf[cw[LC-1:0]] <= {1'b1, pend + 1'b1};", "cf[cw[LC-1:0]] <= {1'b1, pend};", 'a discarded line does not free its place'),
    (R, "if (v_last) begin cf", "if (1'b0) begin cf", 'lines of a bad message never freed'),
    (R, "midway <= k_n != 0; verify <= k_n == 0;", "midway <= k_n != 0; verify <= 1'b0;", 'messages of credits alone never delivered'),
    (R, "wire [6:0]     al_4k = 7'd64 - {1'b0, c_pos[5:0]};", "wire [6:0]     al_4k = 7'd64;", 'read burst across 4 KB'),
    (R, "wire           cf_room = (cw - cr) < (LC+1)'((1 << LC) - 2);", "wire           cf_room = 1'b1;", 'queue towards the delivery that overflows'),
    # polls
    (R, "poll_now && poll_n != 4'(NPOLL) &&", "poll_now &&", 'more than 8 polls'),
    (R, "g_dc[i] != 0 && !g_dc[i][23]", "g_dc[i] != 0", '`tail` that goes back'),
    (R, "g_dl[i] != 0 && !g_dl[i][23]", "g_dl[i] != 0", '`head` that goes back'),
    (R, " && g_c[i][63:48] == session && ", " && ", 'bell of another session'),
    (R, "if (g_oc[i] <= ring_size) tail", "tail", 'impossible `tail` accepted', "; else e_bell <= 1'b1;\n          end\n          if (g_dl", ";\n          end\n          if (g_dl"),
    (R, "if (g_dl[i] <= g_ol[i]) head_to", "if (1'b1) head_to", 'impossible `head` accepted'),
    (R, "who = i == self ? 4'd8 : {1'b0, i};", "who = {1'b0, i};", 'the place of the host read as its own'),
    (R, "poll_count + 16'd1 >= cadence", "poll_count + 16'd1 >= 16'd48", 'cadence of register 7 ignored'),
    (R, " && !(line_can && line_turn);", ";", 'the polls always go before the lines'),
    (R, "sf[sw[2:0]] <= r1_err ? 512'd0 : r1_d;", "sf[sw[2:0]] <= r1_d;", 'a poll with SLVERR believed'),
    (R, "!k_ok || k_err ||", "!k_ok ||", 'a header with SLVERR believed'),
    (R, "spoiled <= spoiled || k_err;", "spoiled <= spoiled;", 'a line with SLVERR believed'),
    (R, "rr_read <= c_p == 4'd8 ? 4'd0 : c_p + 4'd1;", "rr_read <= 4'd0;", 'the reader does not go round the participants'),
    # delivery
    (R, "x_q[140:136] != 0 && cr_n != 0", "1'b0", 'new credits over those not given yet'),
    (R, ": o_v && !o_ready);", ": 1'b0);", '`rx_pronto` ignored in the delivery'),
    (R, "r <= r + (BB+1)'(d_reads) + ct[BB:0];", "r <= r + ct[BB:0];", 'room lost between a delivery and a discard'),
    (R, "o_last <= h_line + 8'd1 == h_n;", "o_last <= h_line == h_n;", '`rx_ultima` late'),
    # errors and stop
    (R, "if (how_long[p] == 2'd2)", "if (how_long[p] == 2'd0)", 'error 6 too early'),
    (R, "if (falls[p]) rereading[p] <= 1'b1;", "", 'error 6 never'),
    (R, "if (moves_on[p]) begin rereading[p] <= 1'b0; ", "if (moves_on[p]) begin ", 'false error 6: who went ahead stays marked'),
    (R, "e_rresp <= !rst && m_rvalid && m_rresp != 2'd0;", "e_rresp <= 1'b0;", 'RRESP ignored'),
    (R, "!m_arvalid && outstanding == 0;", "1'b1;", '`stopped` with reads in flight'),
    # the module
    (S, "active[{1'b0, me}] = 1'b0;", "", 'myself like any other participant'),
    (S, "(write && !always_ok && on) || ", "", 'registers written while on'),
    (S, " || (turn_on && !stopped);", ";", 'turning on before `stopped`'),
    (S, "if (turn_on) begin errors <= '0; counters <= '0; end", "", 'errors and counters not cleared'),
    (S, "assign o_ready = rx_free && lw == lr;", "assign o_ready = rx_free;", 'a line lost when there is one from itself'),
    (S, ".cred_pronto(!cr_local)", ".cred_pronto(1'b1)", 'a credit lost when there is one from itself'),
    (S, "wire rx_free = !rx_v || rx_pronto;", "wire rx_free = 1'b1;", '`rx_pronto` ignored at the output'),
    (S, "(LL+1)'((1 << LL) - 4);", "(LL+1)'(1 << LL);", 'queue towards itself without margin'),
    (S, "assign cr_pronto = on && (cr_self || m_cr_ready);", "assign cr_pronto = cr_self || m_cr_ready;", 'credits taken while off'),
    (S, "if (rst || !on) begin rx_v <= 1'b0; cred_v <= 1'b0; end", "if (rst) begin rx_v <= 1'b0; cred_v <= 1'b0; end", 'lines to the machine while off'),
    (S, "idle <= on && m_idle && lw == lr;", "idle <= on && m_idle;", '`idle` with lines queued for itself'),
    # the host part
    (HO, "h->session = (uint16_t)(s >= 0xFFFF ? 1 : s + 1);", "h->session = 1; (void)s;", 'session always 1'),
    (HO, "i < h->all; i++) h->p", "i < h->n; i++) h->p", 'the FPGAs this program does not use stay on'),
    (HO, "if (h->all < h->n || h->all > 8) return -1;", "if (h->all > 8) return -1;", '`all` forgotten: it says "stopped" all the same'),
    (HO, "while (fnxs_status(h, i) != FNXS_STOPPED && us", "while (i < h->n && fnxs_status(h, i) != FNXS_STOPPED && us", 'an FPGA that is not used and does not stop passes for stopped'),
    (HO, "h->p.read(h->p.ctx, i, FNXS_R_ID) != FNXS_IDENTITY || ", "", 'identity not checked'),
    (HO, " || h->p.read(h->p.ctx, i, FNXS_R_VERSION) != 1", "", 'version not checked'),
    (HO, "h->f[i].give_back[h->f[i].rw++ % FNXS_CREDIT_QUEUE]", "h->f[i].give_back[h->f[i].rw++ % 512]", 'the credit queue of the host goes wrong at the wrap'),
    (HO, "if (lines > FNXS_MAX_LINES) { h->error |= 4; return -1; }", "", 'the host sends more than 255 lines'),
    (HO, "if (((tail - h->f[i].head) & 0xFFFFFF) <= (1u << h->a)) h->f[i].peer_tail = tail; else h->error |= 1;", "h->f[i].peer_tail = tail;", 'the host accepts an impossible `tail`'),
    (HO, "if (d <= ((h->f[i].tail - h->f[i].head_to) & 0xFFFFFF)) h->f[i].head_to = head; else h->error |= 1;", "h->f[i].head_to = head;", 'the host accepts an impossible `head`'),
    (HO, "if ((v >> 48) != h->session) return;", "", 'the host accepts a bell of another session'),
    (HO, "w0 == (FNXS_MAGIC | (uint32_t)h->session << 16) &&", "", 'the host does not check magic and session of the header'),
    (HO, " && n <= 16 ", " ", 'the host does not check the number of credits'),
    (HO, " && 1 + lines <= rest", "", 'the host takes a message that goes past the tail'),
    (HO, "memset(h->virt[i], 0, fnxs_bell_offset(h->a) + 64);", "{}", 'memory not cleared before turning on again'),
    (HO, "fnxs_status(h, i) != FNXS_STOPPED && us", "!(fnxs_status(h, i) & FNXS_STOPPED) && us", 'a CL that does not answer passes for stopped'),
    (HO, "if (used + 1 + lines > ring_size) return 0;", "if (used + lines > ring_size) return 0;", 'the host writes over a place that was not read'),
    (HO, "return d & 0x800000 ? 0 : d;", "return d;", 'the host goes back with an old bell'),
    (HO, "if (((h->f[i].head - h->f[i].told) & 0xFFFFFF) >= ring_size / 4) fnxs_ring_bell(h, i);", "", 'the host never gives `head` back by itself'),
    (HO, "good = ~fnxs_crc(c, t, 64) == crc;", "good = 1;", 'the host does not check the CRC'),
    (HO, "w1 == (pos | (uint32_t)i << 24)", "1", 'the host does not check the position'),
    (HO, "  h->p.wait_us(h->p.ctx, 1000);\n", "", 'the host does not wait 1 ms'),
    (HO, "  for (int i = 0; i < h->all; i++) if (fnxs_status(h, i) != FNXS_STOPPED) return -1;\n", "", 'the host turns on again without turning off'),
    (HO, "if (h->a < 9 || h->a > 15) return -1;", "", 'the host accepts a ring of the wrong size'),
    (HO, "if (h->n < 1 || h->all < h->n || h->all > 8) return -1;", "", 'the host accepts a wrong number of FPGAs'),
    (HO, "if (fnxs_status(h, i) != FNXS_ON) return -1;", "", 'an FPGA that does not turn on passes for on'),
    (HO, "h->p.write(h->p.ctx, i, r + 6, (uint32_t)present);", "if (present) h->p.write(h->p.ctx, i, r + 6, 1);", 'the FPGAs of the program before stay participants'),
    (HO, "if (h->f[i].aw - h->f[i].ar + n > FNXS_CREDIT_QUEUE) { h->error |= 2; return 0; }", "", 'queue of the credits received that overflows'),
    (HO, "if (h->f[i].rw - h->f[i].rr >= FNXS_CREDIT_QUEUE) { h->error |= 2; return 0; }", "", 'queue of the credits to give back that overflows'),
    (HO, "t[17] = (uint8_t)n;", "t[17] = (uint8_t)(n ? n - 1 : 0);", 'the host loses a credit'),
]
# (kind of build, family, first seed, how many): the shortest first
TESTS = [('n', 'direct', 1, 7), ('n', 'direct', 9, 12), ('n', 'direct', 21, 3), ('n', 'direct', 25, 19), ('n', 'random', 1, 8), ('n', 'self', 1, 6), ('n', 'rxready', 1, 5), ('n', 'reorder', 1, 8),
         ('n', 'stop', 1, 8), ('n', 'direct', 8, 1), ('n', 'direct', 24, 1), ('n', 'full', 1, 5), ('n', 'far', 1, 6), ('n', 'random', 100, 25), ('n', 'reorder', 100, 25),
         ('n', 'stop', 100, 12), ('n', 'rxready', 100, 15), ('p', 'random', 1, 10), ('p', 'direct', 7, 1)]


def one(n):
    f, a, b, what = G[n][:4]
    t0, T = time.time(), tempfile.mkdtemp(prefix=f'fault{n}-')
    try:
        for d in ('rtl', 'host', 'bench'):
            shutil.copytree(os.path.join(HERE, d), os.path.join(T, d), ignore=shutil.ignore_patterns('__pycache__'))
        shutil.copy(os.path.join(HERE, 'build.sh'), T)
        s = open(os.path.join(T, f)).read()
        for x, y in [(a, b)] + ([G[n][4:6]] if len(G[n]) > 4 else []):
            assert s.count(x) == 1, f'fault {n}: {s.count(x)} times: {x}'
            s = s.replace(x, y)
        open(os.path.join(T, f), 'w').write(s)
        built = set()
        for kind, fam, s0, q in TESTS:
            if kind not in built:
                r = subprocess.run(['bash', os.path.join(T, 'build.sh'), os.path.join(T, kind), os.path.join(T, 'rtl'), '000000' if kind == 'n' else 'FFFE00'],
                                   capture_output=True, text=True, env=dict(os.environ, J='1'))
                if r.returncode:
                    return n, False, 'does not build: ' + r.stdout[-300:], time.time() - t0
                built.add(kind)
            # one run at a time: it stops at the first that fails
            for k in range(s0, s0 + q):
                try:
                    r = subprocess.run([os.path.join(T, kind, 'bench'), fam, str(k), '1'], capture_output=True, text=True, timeout=120)
                except subprocess.TimeoutExpired:
                    return n, True, f'{fam} {k}: does not finish in 120 s', time.time() - t0
                if r.returncode:
                    d = r.stdout.splitlines()
                    return n, True, d[0].replace('FAIL ', '') if d else f'{fam} {k}: exits with {r.returncode}', time.time() - t0
        return n, False, 'no test notices', time.time() - t0
    finally:
        shutil.rmtree(T, ignore_errors=True)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('numbers', nargs='*', type=int)
    a = p.parse_args()
    which = a.numbers or [n for n in range(len(G)) if G[n][3]]
    t0, out = time.time(), {}
    with concurrent.futures.ThreadPoolExecutor(a.processes) as e:
        for n, caught, how, t in e.map(one, which):
            out[n] = f'{n:3} {"caught   " if caught else "ESCAPED  "} {G[n][3]} [{G[n][0]}] -> {how[:150]}'
            print(f'{out[n]} ({t:.0f} s)', flush=True)
    seen = sum('caught ' in x for x in out.values())
    last = f'{seen} faults caught out of {len(out)}'
    print(last, f'in {time.time() - t0:.0f} s')
    if not a.numbers:
        with open(os.path.join(HERE, 'results', 'faults.txt'), 'w') as f:
            f.write('\n'.join([*out.values(), last]) + '\n')
    return seen != len(out)


if __name__ == '__main__':
    raise SystemExit(main())
