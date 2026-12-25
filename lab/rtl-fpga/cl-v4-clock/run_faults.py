#!/usr/bin/env python3
"""One fault at a time in our files: at least one test must notice.   run_faults.py [--processes 2] [--part K/N] [--save NAME] [number | group ...]
Each fault: a copy of core-v4-shell/rtl/, one text changed (it must be there exactly once), and `run_tests.py --quick` on the listed tests until one fails. A fault
counts as seen only if the test says what the circuit did wrong (PROOF): a copy that does not build is not a fault seen. The same tests run on a
copy with nothing changed, and must pass. --save writes results/NAME.txt.
Faults of the wires between the clocks and of the constraints: bench/crossings.py --faults and aws/try_constraints.py."""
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
sys.path.insert(0, os.path.join(HERE, 'bench'))
import own_rtl  # noqa: E402

make_rtl = own_rtl.make_rtl
Q, C, F, X, G, T, B = 'fnxk_cross.sv', 'fnxk_control.sv', 'fnxk_flush.sv', 'fnxk_crossing.sv', 'fnxk_clock.sv', 'fnx_cl_f2.sv', 'fnx4_cl.sv'
FULL, LOST, RESET = 'full:0 full:1', 'clock lost:0 clock lost:1 clock lost:2', 'shell reset:0 shell reset:1 shell reset:2 shell reset:3'
FAULTS = [                                                           # (group, file, tests, old text, new text, what it is)
    # the queue
    ('queue', Q, 'fifo', 'return b ^ (b >> 1);', 'return b;', 'pointers not in Gray code'),
    ('queue', Q, 'fifo', "assign w_ready = w_gray != {~r_gray_w[A:A-1], r_gray_w[A-2:0]};", "assign w_ready = 1'b1;", 'a full queue still takes'),
    ('queue', Q, 'fifo', '{~r_gray_w[A:A-1], r_gray_w[A-2:0]}', '{~r_gray_w[A], r_gray_w[A-1:0]}', 'full compared with one bit upside down in place of two'),
    ('queue', Q, 'fifo', 'read = r_open && r_gray != w_gray_r && (!out_v || r_ready)', 'read = r_open && (!out_v || r_ready)', 'an empty queue still gives'),
    ('queue', Q, 'fifo', 'read = r_open && r_gray != w_gray_r && (!out_v || r_ready)', 'read = r_open && r_gray != w_gray_r', 'a row overwritten before it is taken'),
    ('queue', Q, 'crossing', 'read = r_open && r_gray', 'read = r_gray', 'a closed queue still gives'),
    ('queue', Q, 'fifo crossing', "assign w_bin_n = w_clr ? '0 : w_bin", 'assign w_bin_n = w_bin', 'the writing pointer not cleared'),
    ('queue', Q, 'fifo crossing', "assign r_bin_n = r_clr ? '0 : r_bin", 'assign r_bin_n = r_bin', 'the reading pointer not cleared'),
    ('queue', Q, 'fifo crossing', 'out_v <= !r_clr && (read', 'out_v <= (read', 'the row in the output register not forgotten'),
    ('queue', Q, 'fifo', 'if (write) mem[w_bin[A-1:0]] <= w_data;', 'if (w_valid) mem[w_bin[A-1:0]] <= w_data;', 'a full queue still writes'),
    ('queue', Q, 'wires', 'parameter int N = 3,                         // registers', 'parameter int N = 2,                         // registers', 'two registers on the receiving side'),
    ('queue', Q, 'crossing ' + LOST, 'logic [W-1:0] from = {W{INIT}};', "logic [W-1:0] from = '0;", 'the initial value does not reach the sending register'),
    ('control', C, 'crossing ' + LOST, 'fnxk_cross #(.INIT(1\'b1)) u_hold', 'fnxk_cross #(.INIT(1\'b0)) u_hold', 'the core side born out of reset'),
    # start, stop, clock lost
    ('control', C, 'crossing', 'RESET: if (in_reset_f && cnt[9:5] != 0)', "RESET: if (cnt[9:5] != 0)", 'the 250 side does not wait for the core side to be in reset'),
    ('control', C, 'crossing', 'RESET: if (in_reset_f && cnt[9:5] != 0)', 'RESET: if (in_reset_f)', 'trusts what the core side said before the last reset of the shell'),
    ('control', C, 'crossing', "((st == RESET && !in_reset_f) || ", "(", 'waits for ever for a core side with no clock'),
    ('control', C, 'crossing', " || (st == LEAVE && in_reset_f)", '', 'waits for ever for a core side that does not leave the reset'),
    ('control', C, 'crossing', 'LEAVE: if (!in_reset_f) st <= UP;', 'LEAVE: st <= UP;', 'opens while the core side is still in reset'),
    ('control', C, 'crossing', "!= 0) begin st <= CLEAR;", "!= 0) begin st <= LEAVE;", 'the 250 side of the queues never cleared'),
    ('control', C, 'crossing', "if (cnt[3]) begin st <= LEAVE;", "if (1'b1) begin st <= LEAVE;", 'one cycle to clear, and no time for the pointers to arrive'),
    ('control', C, 'crossing ' + LOST, "UP: if (!locked_f) st <= LOST;", "UP: ;", 'a clock lost while running goes unseen'),
    ('control', C, 'crossing ' + LOST, "if (st == LOST || (st == LOCK && &cnt && !locked_f)) restart <= '1;\n    else if", 'if', 'the generator is not started again'),
    ('control', C, 'control crossing', " || (st == LOCK && &cnt && !locked_f)", '', 'the generator is not started again if the clock is lost near a reset of the shell'),
    ('control', C, 'control crossing ' + LOST, 'if (restart == 0 && locked_f) begin', 'if (locked_f) begin', 'trusts `locked` while the generator is in reset'),
    ('control', X, RESET, 'parameter int RETRY = 16 ', 'parameter int RETRY = 10 ', 'the generator is reset again before it has had the time to lock'),
    ('control', C, 'control crossing', "begin st <= LOCK; cnt <= '0; restart <= '1; end", 'st <= LOST;', 'a clock lost while starting, or just as the shell resets, stays lost'),
    ('control', C, 'control crossing', "st <= LOCK; cnt <= '0; restart <= '1; end", "st <= LOCK; cnt <= '0; end", 'back to LOCK without a reset of the generator'),
    ('control', C, 'control crossing', "(!locked_f || slow)", 'slow', 'a clock lost while starting goes unseen'),
    ('control', C, 'control crossing', 'LOST: ;', 'LOST: if (locked_f) st <= RESET;', 'a lost clock that comes back is taken as good'),
    ('control', C, 'crossing ' + RESET, 'if (rst_f) begin\n      st <= LOCK;', "if (rst_f && st != UP) begin\n      st <= LOCK;", 'the reset of the shell does nothing while running'),
    ('control', C, 'crossing', '.next_a(rst_f || !(st == LEAVE || st == UP))', '.next_a(rst_f || !(st == LEAVE || st == UP || st == LOST))', 'the core side not in reset when the clock is lost'),
    ('control', C, 'crossing', 'assign dead = st == LOCK || st == LOST;', 'assign dead = st == LOST;', 'no answers while the generator is not ready'),
    ('control', C, 'crossing', 'assign dead = st == LOCK || st == LOST;', 'assign dead = st == LOCK;', 'no answers with the clock lost'),
    ('control', C, 'crossing ' + LOST, 'assign lost = st == LOST;', "assign lost = 1'b0;", 'the lost clock is not told'),
    ('control', C, 'crossing', 'assign clr_f = st == CLEAR;', "assign clr_f = 1'b0;", 'the queues are not cleared after a reset'),
    ('control', C, 'crossing', 'in_reset && hold_c && &held', 'in_reset && hold_c', 'a reset of the cores of a few cycles'),
    ('control', C, LOST, 'assign mmcm_rst = restart[3];', 'assign mmcm_rst = st == LOST && restart == 4\'d15 && rst_f;', 'reset of the generator only while the shell resets'),
    ('control', C, LOST, 'assign mmcm_rst = restart[3];', "assign mmcm_rst = restart == 4'd14;", 'reset of the generator of one cycle, 4 ns'),
    # register 0x30 empties the queues
    ('flush', F, 'crossing', 'wire        starts = rst_core && !seen;', "wire        starts = 1'b0;", 'register 0x30 does not empty the queues'),
    ('flush', F, FULL, 'wire        starts = rst_core && !seen;', "wire        starts = 1'b0;", 'register 0x30 does not empty the queues, seen by the full exchange'),
    ('flush', F, 'crossing full:4', 'wire        starts = rst_core && !seen;', 'wire        starts = rst_core;', 'emptied again and again while 0x30 is 1'),
    ('flush', F, 'crossing', "if (!rst_core) seen <= 1'b0;", '', 'only the first reset of the cores empties the queues'),
    ('flush', F, 'crossing', "ASK: if (done_c) st <= CLEAR;", "ASK: st <= CLEAR;", 'the core side clears before the 250 side has closed'),
    ('flush', F, 'crossing full:4', "WAIT: if (!done_c) st <= OPEN;", "WAIT: st <= OPEN;", 'the core side opens before the 250 side has finished'),
    ('flush', F, 'crossing', "CLEAR: if (&cnt) st <= WAIT;", "CLEAR: if (cnt == 0) st <= WAIT;", 'one cycle to clear the core side'),
    ('flush', F, 'crossing', 'assign clr_c = rst_c || st == CLEAR;', 'assign clr_c = rst_c;', 'the core side of the queues not cleared'),
    ('flush', F, 'crossing', 'assign clr_c = rst_c || st == CLEAR;', 'assign clr_c = st == CLEAR;', 'the core side of the queues not cleared by the reset'),
    ('flush', F, 'crossing', 'assign closed_c = starts || st != OPEN;', "assign closed_c = 1'b0;", 'the machine sends and receives while the queues are emptied'),
    ('flush', F, 'crossing', 'assign closed_c = starts || st != OPEN;', 'assign closed_c = st != OPEN;', 'the machine closed one cycle late'),
    ('flush', F, 'crossing', 'assign ask = !rst_c && (st == ASK || st == CLEAR);', 'assign ask = (st == ASK || st == CLEAR);', 'asks on during the reset'),
    # the generator
    ('clock', G, 'headers', '.CLKFBOUT_MULT_F(MULT), .CLKOUT0_DIVIDE_F(DIV)', '.CLKFBOUT_MULT_F(DIV), .CLKOUT0_DIVIDE_F(MULT)', 'multiplier and divider exchanged'),
    ('clock', G, 'mirror:0', '.CLKFBOUT_MULT_F(MULT), .CLKOUT0_DIVIDE_F(DIV)', '.CLKOUT0_DIVIDE_F(DIV)', 'the multiplier does not reach the generator'),
    ('clock', G, 'mirror:0', '.CLKIN1_PERIOD(10.0)', '.CLKIN1_PERIOD(4.0)', 'numbers made for another input clock'),
    ('clock', G, 'mirror:0', '.DIVCLK_DIVIDE(1)', '.DIVCLK_DIVIDE(2)', 'half the frequency'),
    ('clock', G, LOST, '.RST(mmcm_rst)', ".RST(1'b0)", 'the reset does not reach the generator'),
    ('clock', G, 'wires', '.LOCKED(locked)', '.LOCKED()', '`locked` not connected'),
    ('clock', G, 'wires', 'BUFG u_bufg (.I(clk_out), .O(clk_core));', 'assign clk_core = clk_out;', 'the clock of the cores without BUFG'),
]
# the crossing: (tests, old, new, what)
FAULTS += [('crossing', X, *x) for x in (
    ('crossing', 'assign c_tx_pronto = tx_room && !closed_c;', 'assign c_tx_pronto = tx_room;', 'the machine sends into closed queues'),
    ('crossing', 'assign c_cr_pronto = cr_room && !closed_c;', 'assign c_cr_pronto = cr_room;', 'the machine gives credits into closed queues'),
    ('crossing', 'assign f_tx_v = tx_v && xopen_f;', 'assign f_tx_v = tx_v;', 'an old row shown to the exchange'),
    ('crossing', 'assign f_cr_v = cr_v && xopen_f;', 'assign f_cr_v = cr_v;', 'an old credit shown to the exchange'),
    ('crossing', 'assign f_rx_pronto = rx_room || !xopen_f;', 'assign f_rx_pronto = rx_room;', 'the exchange waits for closed queues'),
    ('crossing', 'assign f_rx_pronto = rx_room || !xopen_f;', "assign f_rx_pronto = 1'b1;", 'the exchange never waits'),
    ('crossing', 'assign c_rx_v = rx_v && !closed_c;', 'assign c_rx_v = rx_v;', 'an old row given to the machine'),
    ('crossing', 'assign c_cred_v = cred_v && !closed_c;', 'assign c_cred_v = cred_v;', 'an old credit given to the machine'),
    ('crossing', 'wire  xopen_f = open && !closed_f;', 'wire  xopen_f = open;', 'the 250 side works while it is emptied'),
    ('crossing', 'wire  xclr_f = clr_f || closed_f;', 'wire  xclr_f = clr_f;', 'register 0x30 does not clear the 250 side'),
    ('crossing', 'wire  xclr_f = clr_f || closed_f;', 'wire  xclr_f = closed_f;', 'the reset does not clear the 250 side'),
    ('crossing', 'wire  rclr_f = rst_f || clr_f;', 'wire  rclr_f = clr_f;', 'an answer of before the reset of the shell is still there'),
    ('crossing', '.A($clog2(NLOT * 8))) u_cred', '.A(5)) u_cred', 'queue of the credits of 32 rows'),
    ('crossing', '.w_valid(f_rx_v && xopen_f)', '.w_valid(f_rx_v)', 'rows of closed queues are written'),
    ('crossing', '.w_valid(f_cred_v && xopen_f)', '.w_valid(f_cred_v)', 'credits of closed queues are written'),
    ('crossing', '.w_valid(c_tx_v && !closed_c)', '.w_valid(c_tx_v)', 'the machine writes into closed queues'),
    ('crossing', '.w_valid(c_cr_v && !closed_c)', '.w_valid(c_cr_v)', 'credits of the machine written into closed queues'),
    ('crossing', "assign f_tx_v = tx_v && xopen_f;", "assign f_tx_v = tx_v && open && !dead;", 'the exchange sees a row while the queues are emptied'),
    ('crossing', 'wire  ask_goes = ask_v && !closed_c;', 'wire  ask_goes = ask_v;', 'the host reads 0x30 back before the queues work again'),
    ('crossing', 'fnxk_fifo #(.W(66)) u_ask (\n      .w_clk(clk_f), .w_clr(clr_f)', 'fnxk_fifo #(.W(66)) u_ask (\n      .w_clk(clk_f), .w_clr(rst_f || clr_f)', 'the reset of the shell moves the pointer of the OCL requests at once'),
    ('crossing', 'fnxk_fifo #(.W(94)) u_cmd (\n      .w_clk(clk_f), .w_clr(clr_f)', 'fnxk_fifo #(.W(94)) u_cmd (\n      .w_clk(clk_f), .w_clr(rst_f || clr_f)', 'the reset of the shell moves the pointer of the PCIS requests at once'),
    # PCIS
    ('crossing', 'wire         p_takes = ps == P_FREE && !rst_f && (open || dead);', 'wire         p_takes = ps == P_FREE && !rst_f;', 'requests taken while about to open'),
    ('crossing', 'wire         p_takes = ps == P_FREE && !rst_f && (open || dead);', 'wire         p_takes = ps == P_FREE && !rst_f && open;', 'requests not taken with the clock lost'),
    ('crossing', 'wire         p_takes = ps == P_FREE && !rst_f && (open || dead);', 'wire         p_takes = !rst_f && (open || dead);', 'more requests at once'),
    ('crossing', 'assign f_arready = p_takes && !f_awvalid;', 'assign f_arready = p_takes;', 'a write and a read taken together'),
    ('crossing', '(p_none || (open && w_room))', "(p_none || open)", 'beats taken with the queue full'),
    ('crossing', '(p_none || (open && w_room))', '(open && w_room)', 'the beats of a write never end with the clock lost'),
    ('crossing', 'assign f_bvalid = ps == P_ANSWER && (b_v || p_none);', 'assign f_bvalid = ps == P_ANSWER && b_v;', 'no answer to a write with the clock lost'),
    ('crossing', 'assign f_bvalid = ps == P_ANSWER && (b_v || p_none);', 'assign f_bvalid = ps == P_ANSWER;', 'a write answered before the bridge does'),
    ('crossing', 'assign f_rvalid = ps == P_READ && (r_v || p_none);', 'assign f_rvalid = ps == P_READ && r_v;', 'no answer to a read with the clock lost'),
    ('crossing', "b_v ? {b_id, b_resp} : {p_id, SLVERR}", "{p_id, SLVERR}", 'every write is an error'),
    ('crossing', "b_v ? {b_id, b_resp} : {p_id, SLVERR}", "b_v ? {b_id, b_resp} : {p_id, 2'b00}", 'a write lost with the clock is said to be good'),
    ('crossing', "{p_id, 512'('1), SLVERR, p_left == 0}", "{p_id, 512'('1), 2'b00, p_left == 0}", 'a read lost with the clock is said to be good'),
    ('crossing', "{p_id, 512'('1), SLVERR, p_left == 0}", "{p_id, 512'('1), SLVERR, 1'b1}", 'a read lost with the clock ends at once'),
    ('crossing', "{p_id, 512'('1), SLVERR, p_left == 0}", "{16'b0, 512'('1), SLVERR, p_left == 0}", 'a read lost with the clock answered to somebody else'),
    ('crossing', 'p_dead <= dead;', "p_dead <= 1'b0;", 'a request taken with the clock lost waits for the bridge'),
    ('crossing', 'p_left <= p_left - 1\'b1;', '', 'beats of a read not counted'),
    ('crossing', ".w_valid(open && (p_aw || p_ar))", ".w_valid(open && p_aw)", 'reads never reach the bridge'),
    ('crossing', '.w_valid(open && !p_dead && ps == P_WRITE && f_wvalid)', '.w_valid(open && !p_dead && f_wvalid)', 'beats written before their request'),
    ('crossing', '.r_valid(b_v), .r_ready(ps == P_ANSWER && f_bready)', ".r_valid(b_v), .r_ready(1'b1)", 'an answer lost while the shell is not ready'),
    ('crossing', '.r_valid(r_v), .r_ready(ps == P_READ && f_rready)', ".r_valid(r_v), .r_ready(1'b1)", 'beats lost while the shell is not ready'),
    ('crossing', 'assign c_bready = b_room;', "assign c_bready = 1'b0;", 'the bridge never gives its answer'),
    ('crossing', 'assign c_rready = r_room;', "assign c_rready = 1'b1;", 'beats of the bridge lost with the queue full'),
    ('crossing', '.r_ready(cmd_we ? c_awready : c_arready)', '.r_ready(c_awready || c_arready)', 'a request leaves before the bridge takes it'),
    ('start crossing', "wire write_ahead = f_awvalid || ps == P_WRITE || ps == P_ANSWER;", "wire write_ahead = ps == P_WRITE || ps == P_ANSWER;", 'a write waiting at the port not told to the bridge'),
    ('start crossing', "wire write_ahead = f_awvalid || ps == P_WRITE || ps == P_ANSWER;", "wire write_ahead = f_awvalid || ps == P_ANSWER;", 'a write with beats still to come not told to the bridge'),
    ('start crossing', "wire write_ahead = f_awvalid || ps == P_WRITE || ps == P_ANSWER;", "wire write_ahead = f_awvalid || ps == P_WRITE;", 'a write not yet answered not told to the bridge'),
    # OCL
    ('crossing', "localparam logic [31:0] STATUS = 32'h34", "localparam logic [31:0] STATUS = 32'h38", 'register 0x34 in another place'),
    ('crossing', "DEAD_VALUE = 32'hBAAD_C1DF", "DEAD_VALUE = 32'h0", 'reads 0 with the clock lost'),
    ('crossing', "{16'(MHZ10), 14'b0, lost, open}", "{16'(MHZ10), 14'b0, open, lost}", 'the two bits of 0x34 exchanged'),
    ('crossing', "{16'(MHZ10), 14'b0, lost, open}", "{16'(MHZ10 / 10), 14'b0, lost, open}", 'frequency of 0x34 in MHz'),
    ('crossing', '&& (o_status || open || dead);', '&& (open || dead);', '0x34 does not answer while about to open'),
    ('crossing', '&& (o_status || open || dead);', '&& (o_status || open);', 'the host gets no answer with the clock lost'),
    ('crossing', "else if (dead) begin o_data <= DEAD_VALUE; os <= O_ANSWER; end", '', 'a request cut by the lost clock never ends'),
    ('crossing', 'wire         o_asks = o_takes && !o_status && open;', 'wire         o_asks = o_takes && open;', '0x34 also goes to the bridge'),
    ('crossing', 'assign f_ocl_arready = o_takes && !o_write;', 'assign f_ocl_arready = o_takes;', 'a write also takes a read'),
    ('crossing', 'wire         p_none = p_dead || dead;', 'wire         p_none = p_dead;', 'a request cut by the lost clock waits for the bridge'),
    ('crossing', "O_ANSWER: if (o_we ? f_ocl_bready : f_ocl_rready) os <= O_FREE;", "O_ANSWER: os <= O_FREE;", 'an answer shown for one cycle only'),
    ('crossing', "if (rst_c || ask_next) begin\n        aw_sent", "if (rst_c) begin\n        aw_sent", 'only the first request gets to the bridge'),
    ('crossing', 'assign c_ocl_awvalid = ask_goes && ask_we && !aw_sent;', 'assign c_ocl_awvalid = ask_goes && ask_we;', 'the address of a write given twice'),
    ('crossing', 'assign c_ocl_wvalid = ask_goes && ask_we && !w_sent;', 'assign c_ocl_wvalid = ask_goes && ask_we;', 'the data of a write given twice'),
    ('crossing', 'assign c_ocl_arvalid = ask_goes && !ask_we && !ar_sent;', 'assign c_ocl_arvalid = ask_goes && !ask_we;', 'the address of a read given twice'),
    ('crossing', 'ask_we ? c_ocl_bresp : c_ocl_rresp, c_ocl_rdata}', "2'b10, c_ocl_rdata}", 'error answers from a bridge that gives none'),
    ('start crossing', 'assign c_write_ahead = ask_v && ask_we && ask_ahead;', "assign c_write_ahead = 1'b0;", 'the bit of the writes under way stops in the crossing'),
)]
FAULTS += [
    # bridge and top
    ('bridge', B, 'start', '|| ps == P_BRESP || write_ahead;', '|| ps == P_BRESP;', 'the bridge does not look at write_ahead'),
    ('bridge', B, 'start', '|| ps == P_BRESP || write_ahead;', "|| ps == P_BRESP || 1'b1;", 'the bridge always sees a write under way'),
    ('bridge', B, FULL, 'assign o_rst_core = rst_core;', "assign o_rst_core = 1'b0;", 'register 0x30 does not leave the bridge'),
    ('top', T, FULL, '.o_rst_core(rst_core)', '.o_rst_core()', 'register 0x30 does not reach the queues'),
    ('top', T, 'wires', '.clk(clk_core), .rst_n(rst_n_core),', '.clk(clk_main_a0), .rst_n(rst_n_core),', 'the bridge on the clock of the shell'),
    ('top', T, 'mirror:0 ' + LOST, '.clk(clk_core), .rst_n(rst_n_core),', ".clk(clk_core), .rst_n(1'b1),", 'the bridge never reset'),
    ('top', T, 'connections', '.rx_pronto(x_rx_pronto),\n    .tx_v', ".rx_pronto(1'b1),\n    .tx_v", 'the exchange does not wait for the queue'),
    ('top', T, 'headers', '.MHZ10(`FNXK_MHZ10)', '.MHZ10(2000)', '0x34 always says 200 MHz'),
    ('top', T, 'headers', '.MULT(`FNXK_MULT)', '.MULT(16.0)', 'the multiplier is not the one of the header'),
    ('top', T, 'connections', '.ocl_rready(x_ocl_rready), .*);', '.ocl_rready(x_ocl_rready), .cl_sh_pcim_bready(), .*);', 'a port of the exchange left open'),
    ('top', T, 'wires', '.NLOT(NLOT)) u_crossing', '.NLOT(4)) u_crossing', 'the queue of the credits too small'),
    ('top', T, 'same', '.CROSSING(CROSSING), .MHZ10', '.CROSSING(1), .MHZ10', 'the crossing cannot be turned off'),
]
# every wire of the crossing in the top, cut on both sides: the list of the connections sees them all in seconds, the programs do not (bench/top_wires.py)
INTO = dict(f=('ocl_awaddr', 'ocl_awvalid', 'ocl_wdata', 'ocl_wvalid', 'ocl_bready', 'ocl_araddr', 'ocl_arvalid', 'ocl_rready', *(n for n in make_rtl.PCIS if n not in make_rtl.FROM_CL),
                'tx_pronto', 'cr_pronto', 'rx_v', 'rx_lotto', 'rx_corsa', 'rx_k', 'rx_riga', 'rx_ultima', 'rx_d', 'cred_v', 'cred_lotto'))
ALL = [f'ocl_{n}' for n in make_rtl.OCL] + make_rtl.PCIS + list(make_rtl.LINKS)
for n in ALL:
    outer = f'x_{n}' if n.startswith('ocl_') or n in make_rtl.LINKS else make_rtl.shell(n)
    inner = n if n.startswith('ocl_') or n in make_rtl.LINKS else f'c_{n}'
    for side, net in (('f', outer), ('c', inner)):
        is_input = (n in INTO['f']) == (side == 'f')
        always = n.endswith(('ready', 'pronto')) and is_input
        FAULTS.append(('wires', T, 'connections', f'.{side}_{n}({net})', f'.{side}_{n}({"1" + chr(39) + "b1" if always else chr(39) + "0" if is_input else ""})',
                       f'{n}, {"250 MHz" if side == "f" else "core"} side, {"always 1" if always else "cut"}'))
# no fault at all: the circuit does the same, and here is why. They must go unseen
SAME = {
    'the initial value does not reach the sending register': 'the 250 side has its clock from the beginning and writes the right value at the first edge, long before the core side has done anything',
    'trusts `locked` while the generator is in reset': '`locked` falls a few cycles later, in the first 32 cycles of RESET, with nothing open yet: everything begins again from LOCK, with one more reset of the generator',
    'one cycle to clear, and no time for the pointers to arrive': 'the end of the reset takes as many registers as the pointers to get to the core side, and one more',
    'the core side opens before the 250 side has finished': 'what the machine sends waits in the queue until the 250 side opens; the next 0x30 comes after two accesses of the host',
    'the machine closed one cycle late': 'in that cycle the machine is already going into reset: what it gives is cleared, what it takes is forgotten',
    'a write also takes a read': 'the tap of the exchange never has both on (exchange_ocl_tap.sv: one state, one request)',
    'asks on during the reset': 'the state is OPEN one cycle later, and the 250 side is closed anyway',
}
FAIL = r' \d+: (Difference|NonAdatto|AssertionError): '
PROOF = {'lint': r'%Warning-\w+: \S*/rtl/\w+\.sv:\d+', 'fifo': r'row \d+ wrong|rows not come out', 'connections': r'connections: WRONG u_\w+\.\w+ is not connected to', 'crossing': r'case \d+, cycle \d+, core period \d+ ps: ', 'control': r'case \d+, reset of \d+ cycles, clock lost', 'wires': r'WRONG ', 'start': r'ERROR at case \d+',
         'same': r': [0-9a-f]{16}/\d+.* and there [0-9a-f]{16}/', 'other': FAIL, 'headers': FAIL}


def one(n, build, fault=None):
    _group, path, tests, old, new, _name = fault or FAULTS[n]
    d = os.path.join(build, str(n))
    rtl = os.path.join(d, 'rtl')
    shutil.copytree(make_rtl.RTL, rtl)
    p = os.path.join(rtl, path)
    text = open(p, encoding='utf-8').read()
    if text.count(old) != 1:
        return False, f'the text to change is there {text.count(old)} times'
    with open(p, 'w', encoding='utf-8') as f:
        f.write(text.replace(old, new))
    said, t0 = 'every test passes', time.time()
    for test in re.findall(r'(?:clock lost|shell reset|\w+)(?::\d+)?', tests):
        cmd = [sys.executable, os.path.join(HERE, 'run_tests.py'), '--quick', '--processes', '2', test]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, env=dict(os.environ, FNXK_RTL=rtl, FNXK_BUILD=os.path.join(d, 'build'), FNX4_CARTELLA=os.path.join(build, 'model')), timeout=1500)
        except subprocess.TimeoutExpired:
            return False, f'{test} never ends'
        if r.returncode:
            first = next((x for x in r.stdout.splitlines() if x.startswith('WRONG')), '')
            if not re.search(PROOF.get(test, PROOF['other']), first) or re.search(r'does not build|error:', first + r.stderr):
                return False, 'it does not build, or the test does not start: ' + (first + r.stderr)[-500:]
            shutil.rmtree(d, ignore_errors=True)
            return True, re.sub(r'\s+', ' ', first)[6:230] + f' ({time.time() - t0:.0f} s)'
    shutil.rmtree(d, ignore_errors=True)
    return False, said


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=2)
    a.add_argument('--part', default='0/1')
    a.add_argument('--save')
    a.add_argument('which', nargs='*')
    a = a.parse_args()
    k, n = (int(x) for x in a.part.split('/'))
    which = [i for i, f in enumerate(FAULTS) if not a.which or f[0] in a.which or str(i) in a.which][k::n]
    unknown = set(a.which) - {f[0] for f in FAULTS} - {str(i) for i in range(len(FAULTS))}
    if unknown or not which:
        sys.exit(f'no fault to try: {" ".join(sorted(unknown)) or a.part}')
    lines, right, t0 = [], 0, time.time()
    bad = make_rtl.check()
    if bad:
        sys.exit('\n'.join(bad))
    with tempfile.TemporaryDirectory(prefix='clock-faults-') as build, concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        # first with nothing changed: a test that always fails sees every fault
        tests = ' '.join(dict.fromkeys(t for i in which for t in re.findall(r'(?:clock lost|shell reset|\w+)(?::\d+)?', FAULTS[i][2])))
        good, said = one('none', build, ('', T, tests, 'module fnx_cl_f2\n', 'module fnx_cl_f2 \n', ''))
        lines.append(f'nothing changed: {"every test passes" if not good and said == "every test passes" else "NOT PASSED: " + said}')
        print(lines[0], flush=True)
        for i, (seen, note) in zip(which, pool.map(lambda i: one(i, build), which)):
            f = FAULTS[i]
            wanted = f[5] not in SAME
            ok = seen == wanted and (seen or note == 'every test passes')
            right += ok
            lines.append(f'{"seen  " if seen else "unseen"}{"" if ok else " NOT AS IT MUST BE"} {i} {f[0]}, {f[5]}: {note}' + ('' if wanted else f'; it must go unseen: {SAME[f[5]]}'))
            print(lines[-1], flush=True)
    same = sum(FAULTS[i][5] in SAME for i in which)
    good = right == len(which) and 'NOT PASSED' not in lines[0]
    lines.append(f'{"ALL AS THEY MUST BE" if good else "NOT PASSED"}, part {a.part}: {right} of {len(which)}, of which {same} change nothing and must go unseen; {time.time() - t0:.0f} s')
    print(lines[-1])
    if a.save:
        with open(os.path.join(HERE, 'results', a.save + '.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')
    sys.exit(not good)


if __name__ == '__main__':
    main()
