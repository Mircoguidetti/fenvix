"""The formal jobs and the faults. See run.py."""
JOBS, FAULTS = [], []


def job(name, **k):
    JOBS.append(dict(name=name, **k))


def fault(job, name, file, old, new, expect, **k):
    FAULTS.append(dict(job=job, name=name, file=file, old=old, new=new, expect=expect, **k))


BMC, PDR = "smtbmc bitwuzla", "abc pdr"

# ================================================================ exchange_skid, the original file
SKID = dict(top="skid_props", files=["exchange-shell/rtl/exchange_skid.sv", "extra-exchange-formal/props/skid_props.sv"])
job("skid-bmc", **SKID, params={"W": 8}, mode="bmc", depth=20, engine=BMC)
job("skid-cover", **SKID, params={"W": 8}, mode="cover", depth=12, engine=BMC)
job("skid-w577-prove", **SKID, mode="prove", depth=0, engine=PDR)   # the widest channel: W
job("skid-w8-prove", **SKID, params={"W": 8}, mode="prove", depth=0, engine=PDR)
S = "exchange_skid.sv"
fault("skid-bmc", "stable", S, "if (leaves) m_data <=", "if (leaves || enters) m_data <=", "a_stable")
fault("skid-bmc", "data", S, "m_data <= spare_v ? spare : s_data;", "m_data <= s_data;", "a_data")
fault("skid-bmc", "lost", S, "m_valid <= spare_v || enters;", "m_valid <= enters;", "a_no_hole")
fault("skid-bmc", "double", S, "spare_v <= 1'b0; s_ready <= 1'b1;\n    end else if (enters)", "s_ready <= 1'b1;\n    end else if (enters)", "a_order")
fault("skid-bmc", "three", S, "spare_v <= 1'b1; s_ready <= 1'b0;", "spare_v <= 1'b1;", "a_two")
fault("skid-bmc", "closed", S, "end else s_ready <= !spare_v;", "end else s_ready <= 1'b0;", "a_open")
fault("skid-bmc", "blame", S, "spare_v <= 1'b0; s_ready <= 1'b1;\n    end else if (enters)", "spare_v <= 1'b0; s_ready <= !enters;\n    end else if (enters)", "a_blame")
fault("skid-bmc", "reset", S, "m_valid <= 1'b0; spare_v <= 1'b0; s_ready <= 1'b1;\n    end else if (leaves)", "spare_v <= 1'b0; s_ready <= 1'b1;\n    end else if (leaves)", "a_reset")

# ================================================================ exchange_ocl_tap, the original file
TAP = dict(top="tap_props", files=["exchange-shell/rtl/exchange_ocl_tap.sv", "extra-exchange-formal/props/tap_props.sv"])
TIME = dict(TAP, defs={"TIME": 1, "WAIT": 2, "TW": 18, "TR": 36})
job("tap-bmc", **TAP, mode="bmc", depth=30, engine=BMC)
job("tap-cover", **TAP, mode="cover", depth=30, engine=BMC)
job("tap-prove", **TAP, mode="prove", depth=0, engine=PDR)
job("tap-time-prove", **TIME, mode="prove", depth=0, engine=PDR)
T = "exchange_ocl_tap.sv"
fault("tap-bmc", "one-aw", T, "assign s_awready = !aw_here && !rst;", "assign s_awready = !rst;", "a_one_aw")
fault("tap-bmc", "one-w", T, "assign s_wready  = !w_here && !rst;", "assign s_wready  = !rst;", "a_one_w")
fault("tap-bmc", "one-ar", T, "assign s_arready = !ar_here && !rst;", "assign s_arready = !rst;", "a_one_ar")
fault("tap-bmc", "early-write", T, "end else if (aw_here && w_here) begin", "end else if (aw_here) begin", "a_pass_aw")
fault("tap-bmc", "early-w", T, "end else if (aw_here && w_here) begin", "end else if (aw_here) begin", "a_pass_w")
fault("tap-bmc", "strobe", T, "st <= m_wstrb == 4'hF ? OWN : ANSWER_WRITE;", "st <= OWN;", "a_own_w")
fault("tap-bmc", "answer-early", T, "end else if (aw_here && w_here) begin", "end else if (aw_here || w_here) begin", "a_b_real")
fault("tap-bmc", "own-not-done", T, "st <= m_wstrb == 4'hF ? OWN : ANSWER_WRITE;", "st <= m_wstrb[2:0] == 3'h7 ? OWN : ANSWER_WRITE;", "a_b_own")
fault("tap-bmc", "bresp", T, "s_bresp <= m_bresp; st", "s_bresp <= 2'b00; st", "a_b_pass")
fault("tap-bmc", "ar-wrong-side", T, "if (!own_r) begin m_arvalid", "if (!own_r || m_araddr[8]) begin m_arvalid", "a_pass_ar")
fault("tap-bmc", "own-r-addr", T, "c_we <= 1'b0; c_addr <= m_araddr[8:2];", "c_we <= 1'b0; c_addr <= m_awaddr[8:2];", "a_own_r")
fault("tap-bmc", "r-data-early", T, "OWN: st <= c_we ? ANSWER_WRITE : OWN_DATA;", "OWN: begin st <= c_we ? ANSWER_WRITE : ANSWER_READ; s_rdata <= c_rd; end", "a_r_data")
fault("tap-bmc", "read-first", T, "2'(write_one) + 2'(write_two) - 2'(write_ends);", "2'(write_one) - 2'(write_ends);", "a_read_after")
fault("tap-bmc", "write-first", T, "2'(write_one) + 2'(write_two) - 2'(write_ends);", "2'(write_one) + 2'(write_two);", "a_write_later")
fault("tap-bmc", "st-aw", T, "if (m_awready) m_awvalid <= 1'b0;", "m_awvalid <= 1'b0;", "a_st_aw")
fault("tap-bmc", "st-w", T, "if (m_wready) m_wvalid <= 1'b0;", "if (m_awready) m_wvalid <= 1'b0;", "a_st_w")
fault("tap-bmc", "st-ar", T, "if (m_arready) m_arvalid <= 1'b0;", "m_arvalid <= 1'b0;", "a_st_ar")
fault("tap-bmc", "st-b", T, "assign s_bvalid  = st == ANSWER_WRITE;", "assign s_bvalid  = st == ANSWER_WRITE && !s_arvalid;", "a_st_b")
fault("tap-bmc", "st-r", T, "assign s_rvalid  = st == ANSWER_READ;", "assign s_rvalid  = st == ANSWER_READ && !s_awvalid;", "a_st_r")
fault("tap-bmc", "reset", T, "m_awvalid <= 1'b0; m_wvalid <= 1'b0; m_arvalid <= 1'b0;\n    end else begin", "m_awvalid <= 1'b0; m_wvalid <= 1'b0;\n    end else begin", "a_reset")
fault("tap-time-prove", "stuck-w", T, "end else if (aw_here && w_here) begin", "end else if (aw_here && w_here && !ar_here) begin", "a_w_time", mode="bmc", depth=80, engine=BMC)
fault("tap-time-prove", "stuck-r", T, "end else if (write_ends && ahead != 2'd0)", "end else if (write_ends && ahead == 2'd1)", "a_r_time", mode="bmc", depth=80, engine=BMC)

# ================================================================ fnxs_send
X, P = "scambio-pcim/rtl/", "extra-exchange-formal/props/"
IND = dict(top="send_ind", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_ind.sv"], read="read_slang --threads 1 --top send_ind", mode="prove")
job("send-ind", **IND, depth=2, engine="smtbmc --keep-going bitwuzla",
    uses={"i_far_e": ["i_link_g", "i_in_g", "cf_p.i_link_f", "cf_p.i_in_f", "i_front"], "i_far_z": ["i_far_e", "i_link_e", "i_in_e", "cm_p.i_link_m", "cm_p.i_in_m"],
          "i_far_l": ["i_far_z", "i_link_z1", "i_link_z2", "i_link_z3", "i_in_z1", "i_in_z2", "i_in_z3"], "i_far_y": ["i_far_l", "cl_p.i_link_l", "cl_p.i_in_l"],
          "cf_p.i_far_f": ["i_link_g", "i_in_g", "cf_p.i_link_f", "cf_p.i_in_f"], "cm_p.i_far_m": ["i_far_e", "i_link_e", "i_in_e", "cm_p.i_link_m", "cm_p.i_in_m"],
          "cl_p.i_far_c": ["i_far_l", "cl_p.i_link_l", "cl_p.i_in_l"],
          "i_ah_y": ["i_far_y", "i_link_y3", "i_in_y3", "i_link_y2", "i_in_y2", "i_t_y1", "i_t_y2", "i_t_y3", "i_ti"], "i_ah_l": ["cl_p.i_far_c", "i_t_lf", "i_ti"],
          "i_ah_z": ["i_far_z", "i_link_z3", "i_in_z3", "i_link_z2", "i_in_z2", "i_t_z1", "i_t_z2", "i_t_z3", "i_ti"], "i_ah_m": ["cm_p.i_far_m", "i_t_mf", "i_ti"],
          "i_ah_b": ["cf_p.i_far_f", "i_far_e", "i_t_e", "tf.i_t_f", "i_mrc", "i_ti", "i_kline"]},
    cases={x: ("loc", range(15)) for x in ("i_sent", "i_where")},          # case by case over the place of the message followed
    near={"cl_p.i_in_l": ([r"i_far_l", r"cl_p\[#\]\.i_(in|link)_l", r"i_full", "i_g"], [])})


def recv_cases(nid):                         # some properties go case by case over the first read of the queue, or over the read that carries the line followed
    return {"id.i_first": ("case_q1", range(nid)), "tr.i_ap1": ("dut.r1_t", range(nid)), "i_r1p": ("dut.r1_t", range(nid)), "tr.i_fr": ("dut.q_t", range(nid)), "tr.i_ap3": ("dut.r3_t", range(nid)), **{x: ("tr[#].case_ti", range(nid)) for x in ("tr.i_buf", "tr.i_q4", "tr.i_q5", "tr.i_q6", "tr.i_q7")}}


RIND = dict(local=["tr.far.i_far", "id.i_bk", "id.i_bk2", "id.i_bk3", "i_r1p", "tr.i_ap1", "tr.i_ap2", "tr.i_ap3", "tr.i_sc1", "tr.i_sc0", "tr.i_sc", "tr.i_sd", "tr.i_fr", "tr.i_nk", "a_crc", "a_crc_step", "a_head_msg"], top="recv_ind", files=[X + "fnxs_crc.svh", X + "fnxs_receive.sv", P + "recv_ind.sv"], read="read_slang --threads 1 --top recv_ind", mode="prove",
            uses={"a_head_msg": ["i_vr", "i_vp", "i_ph", "i_mp", "i_hp2"], "tr.i_sd": ["tr.i_sg", "tr.i_sc"], "tr.i_sc": ["tr.i_sc1", "tr.i_sc0"], "a_crc": ["i_hp4", "tr.i_sd"], "a_crc_step": ["i_ms", "tr.i_sd"], "tr.i_fr": ["tr.far.i_far", "tr.i_st", "tr.i_q1", "i_q", "i_ak", "id.i_len", "id.i_bk"], "tr.i_nk": ["i_b3", "tr.i_q1", "id.i_arr"], "tr.i_sc1": ["i_r4", "tr.i_gt"], "tr.i_sc0": ["tr.i_g4", "tr.i_gk"], "i_hd2": ["i_pc0"], "i_hd3": ["i_pc0", "pl.i_cf1", "i_hd2"], "i_ld": ["i_hd1", "i_hd2", "i_hd3"], "i_hc2": ["i_hp1", "i_hp2"],
                  "id.i_bk": ["id.i_first", "id.i_done", "id.i_where", "id.i_len", "i_q", "i_ak"],
                  "id.i_bk2": ["id.i_first", "id.i_done", "id.i_where", "id.i_arr", "id.i_fin", "id.i_len", "id.i_bk", "i_q", "i_ak"],
                  "id.i_bk3": ["id.i_first", "id.i_done", "id.i_where", "id.i_arr", "id.i_fin", "id.i_len", "id.i_bk", "i_q", "i_ak"],
                  "tr.far.i_far": ["id.pair.i_pair", "tr.i_q1", "tr.i_st", "id.i_bk", "id.i_len"], 
                  "i_r1p": ["id.i_len", "id.i_arr", "id.i_bk", "id.i_bk2", "id.i_busy", "id.i_none", "i_ak", "i_r1"],
                  "tr.i_ap1": ["tr.far.i_far", "tr.i_q1", "tr.i_q2", "tr.i_st", "id.i_len", "id.i_arr", "id.i_bk", "id.i_busy", "id.i_none", "i_ak", "i_r1", "i_r1p"],
                  "tr.i_ap2": ["i_r1p", "i_keep", "i_wr", "tr.i_pos", "tr.i_st", "i_ak"],
                  "tr.i_ap3": ["tr.far.i_far", "tr.i_q1", "tr.i_st", "id.i_len", "id.i_bk", "id.i_arr", "i_b3", "id.i_bk3", "tr.i_q2", "i_ak"]},
            near={"a_head_msg": ([], [r"i_v[rp]", "i_ph", "i_mp", "i_hp2"]), "tr.i_sd": ([], [r"tr\[#\]\.i_s[gc]"]), "tr.i_sc": ([], [r"tr\[#\]\.i_sc[01]"]), "a_crc": ([], [r"i_hp4", r"tr\[0\]\.i_sd"]), "a_crc_step": ([], [r"i_ms", r"tr\[1\]\.i_sd"]), "tr.i_sc1": ([], [r"i_r4", r"tr\[#\]\.i_gt"]), "tr.i_sc0": ([], [r"tr\[#\]\.i_g4", r"tr\[#\]\.i_gk"]), "id.i_first": ([r"id\[#\]\.(pair\[\d+\]\.i_pair|i_first|i_where|i_len|i_bk)", r"id\[\d+\]\.pair\[#\]\.i_pair", r"qs\[[12]\]\.i_(qid|base)", "i_ak", "i_q", "i_qn"], [])},
            cases=recv_cases(24))
job("recv-ind", **RIND, depth=2, engine="smtbmc --keep-going bitwuzla")
job("recv-ind8", **{**RIND, "cases": recv_cases(8)}, defs={"NID": 8}, depth=2, engine="smtbmc --keep-going bitwuzla")    # 8 reads of lines in flight instead of 24
job("recv-more", **{**RIND, "cases": recv_cases(8)}, defs={"NID": 8, "MORE": 1}, depth=2, engine="smtbmc --keep-going bitwuzla")

# every fault: (name, text, broken text, the property that must see it, depth). The property is checked from the reset, all the others are taken away
S = "fnxs_send.sv"
for _name, _old, _new, _exp, _depth in [
    ("aw-stable", "if (m_awready) m_awvalid <= 1'b0;", "m_awvalid <= 1'b0;", "a_aw_stable", 24),
    ("cr-off", "assign cr_pronto = !c0_v && !clear;", "assign cr_pronto = !c0_v;", "a_cr_off", 8),
    ("cleared", "tx_pronto <= !clear && used_lines", "tx_pronto <= used_lines", "a_cleared", 8),
    ("w-after", "g_v <= fw != fr;", "g_v <= 1'b1;", "a_w_after", 24),
    ("w-last", "wire           g_last = g_rest == 7'd1;", "wire           g_last = g_rest <= 7'd2;", "a_w_last", 24),
    ("w-strb", "s_bell ? 64'hFF << {me, 3'd0}", "s_bell ? 64'hFF", "a_w_strb", 24),
    ("quiet", "&& !m_wvalid && outstanding == 0;", "&& !m_wvalid;", "a_quiet", 24),
    ("quiet-stays", "&& !g_v && !s_v && !m_wvalid && outstanding == 0;", "&& !g_v && !s_v && !m_wvalid && (outstanding == 0 || m_bvalid);", "a_quiet_stays", 24),
    ("aw-on", "if (clear) begin\n      es <= E_CHOOSE; to_ring", "if (rst) begin\n      es <= E_CHOOSE; to_ring", "a_aw_on", 24),
    ("aw-known", "(i_p != 4'd9 && active[i_p]);", "(i_p != 4'd9);", "a_aw_known", 26),
    ("aw-bell", "e_base | {58'd0, me, 3'd0}", "e_base | {58'd0, 3'd0, me}", "a_aw_bell", 24),
    ("aw-ring", "in_ring = pos & ((24'd1 << a) - 24'd1);", "in_ring = pos | (24'd1 << a);", "a_aw_ring", 24),
    ("aw-4k", "wire [6:0]    al_4k = 7'd64 - {1'b0, e_pos[5:0]};", "wire [6:0]    al_4k = 7'd64;", "a_aw_4k", 100),
    ("w-stable", "wire           moves = !m_wvalid || m_wready;", "wire           moves = 1'b1;", "a_w_stable", 24),
    ("head-true", "{BB{1'b0}}, head_from[e_p], tail_told[e_p]}", "{BB{1'b0}}, head_from[e_p] + 24'd1, tail_told[e_p]}", "a_head_true", 24),
    ("bell-head", "{BB{1'b0}}, head_from[e_p], tail_told[e_p]}", "{BB{1'b0}}, head_from[e_p] ^ 24'h100, tail_told[e_p]}", "a_bell_head", 26),
    ("aw-place", "tail[t_p] <= tail[t_p] + 24'(t_lines);", "tail[t_p] <= tail[t_p] + 24'(t_lines) + 24'd1;", "a_aw_place", 32),
    ("tail-step", "tail[t_p] <= tail[t_p] + 24'(t_lines);", "tail[t_p] <= tail[t_p] + 24'd300;", "a_tail_step", 20),
    ("tail-room", "tail[t_p] <= tail[t_p] + 24'(t_lines);", "tail[t_p] <= tail[t_p] - 24'(t_lines);", "a_tail_room", 20),
    ("bell-tail", "tail_told[e_p] <= e_pos + 24'(e_len);", "tail_told[e_p] <= e_pos + 24'(e_len) + 24'd1;", "a_bell_tail", 30),
    ("bell-session", "s_h <= g_bell ? {8{session, g_c}}", "s_h <= g_bell ? {8{16'd1, g_c}}", "a_bell_session", 24),
    ("h-fixed", "64'd0, 5'd0, me, tail[t_p], session", "64'd0, 8'd0, tail[t_p], session", "a_h_fixed", 24),
    ("h-zero", "{cr_all, 64'd0, 32'd0, 16'd0,", "{cr_all, 64'd0, 32'd0, 16'd1,", "a_h_zero", 24),
    ("accept", "i_right = i_line != 8'd255 && (midway", "i_right = (midway", "a_accept", 6),
    ("self", "assign self_v = i_v && i_self && !discard && i_right;", "assign self_v = i_v && i_self && !discard;", "a_self", 6),
    ("e-lot", "e_lot  <= !clear && i_v && !discard && !i_right;", "e_lot  <= !clear && i_v && !i_right;", "a_e_lot", 8),
    ("e-off", " || (c0_v && !c0_known));\n    if (clear) begin midway", ");\n    if (clear) begin midway", "a_e_off", 8),
    ("self-d", "assign {self_lot, self_run, self_k,", "assign {self_run, self_lot, self_k,", "a_self_d", 6),
    ("line-data", "if (!g_first) g_w <= g_w + 1'b1;", "g_w <= g_w + 1'b1;", "a_line_data", 28),
    ("line-head", "t_data ? {t_k, t_run, t_lot} : 64'd0", "t_data ? {t_k, t_lot, t_run} : 64'd0", "a_line_head", 28),
    ("line-last", "i_line + 8'd1, w0[BB-1:0]};", "i_line + 8'd2, w0[BB-1:0]};", "a_line_last", 28),
    ("h-lot", "t_data ? {t_k, t_run, t_lot} : 64'd0", "t_data ? {t_k, 16'd0, t_lot} : 64'd0", "a_h_lot", 28),
    ("cr-value", "4'(g)) m[c0_p] <= c0_l;", "4'(g)) m[c0_p] <= cr_lotto;", "a_cr_value", 28),
    ("cr-n", "(cr_n[c0_p] != 5'd16 && !(take && t_p == c0_p)));", "cr_n[c0_p] != 5'd16);", "a_cr_n", 32),
    ("cr-zero", "5'(g) < cr_n[t_p] ? m[t_p] : 16'd0;", "m[t_p];", "a_cr_zero", 28),
    ("crc", "z3_c <= ~(crc_join(z2_p) ^ z2_s);", "z3_c <= crc_join(z2_p) ^ z2_s;", "a_crc", 28),
    ("idle", "&& z_n == 0 && mw == mr && es != E_LINES", "&& z_n == 0 && es != E_LINES", "a_idle", 28),
    ("idle-lines", "&& !y3_end && dw == dr && !c0_v", "&& !y3_end && !c0_v", "a_idle_lines", 28)]:
    fault("send-ind", _name, S, _old, _new, _exp, mode="bmc", depth=_depth, engine=BMC)
R = "fnxs_receive.sv"
for _name, _old, _new, _exp, _depth in [
    ("ar-stable", "if (m_arready) m_arvalid <= 1'b0;", "m_arvalid <= 1'b0;", "a_ar_stable", 10),
    ("ar-id", "if (!busy[i]) begin id <= 5'(i); id_v <= 1'b1; end", "begin id <= 5'(i); id_v <= 1'b1; end", "a_ar_id", 26),
    ("quiet", "assign quiet = !on && !m_arvalid && outstanding == 0;", "assign quiet = !on && !m_arvalid;", "a_quiet", 12),
    ("quiet-stays", "wire           poll_goes = !clear && ar_ok", "wire           poll_goes = !rst && ar_ok", "a_quiet_stays", 12),
    ("ar-on", "wire           poll_goes = !clear && ar_ok", "wire           poll_goes = !rst && ar_ok", "a_ar_on", 12),
    ("ar-poll", "m_araddr <= my_bell; m_arlen", "m_araddr <= my_bell | 64'd64; m_arlen", "a_ar_poll", 10),
    ("ar-known", "c_base <= ring[c_p];", "c_base <= ring[c_p + 4'd1];", "a_ar_known", 26),
    ("ar-ring", "c_pos & (ring_size - 24'd1), 6'd0}", "c_pos | ring_size, 6'd0}", "a_ar_ring", 26),
    ("ar-4k", "c_len <= c_rest > 16'(al_4k) ? al_4k : c_rest[6:0];", "c_len <= c_rest > 16'd64 ? 7'd64 : c_rest[6:0];", "a_ar_4k", 30),
    ("tail-true", "tail[who(3'(i), me)] <= g_c[i][23:0]; else", "tail[who(3'(i), me)] <= g_c[i][23:0] + 24'd1; else", "a_tail_true", 16),
    ("head-to-true", "head_to[who(3'(i), me)] <= g_c[i][47:24]; else", "head_to[who(3'(i), me)] <= g_c[i][47:24] - 24'd1; else", "a_head_to_true", 16),
    ("head-to", "if (g_dl[i] <= g_ol[i])", "if (1'b1)", "a_head_to", 16),
    ("ar-place", "req[c_p] <= c_pos + 24'(c_len); c_rest", "req[c_p] <= c_pos + 24'(c_len) + 24'd1; c_rest", "a_ar_place", 26),
    ("ar-told", "c_rest <= 16'(tail[c_p] - req[c_p]);", "c_rest <= 16'(tail[c_p] - req[c_p]) + 16'd1;", "a_ar_told", 26),
    ("head-from", "n_message <= 1'b1; moves_on[v_p] <= 1'b1;", "n_message <= v_last; moves_on[v_p] <= 1'b1;", "a_head_from", 32),
    ("only-good", "if (v_last) begin cf[cw[LC-1:0]] <= {1'b1, pend};", "if (v_last) begin cf[cw[LC-1:0]] <= {1'b0, pend};", "a_only_good", 32),
    ("o-data", "buf_m[r1_a] <= r1_d;", "buf_m[r1_a] <= m_rdata;", "a_o_data", 34),
    ("o-head", "h_line <= h_line + 8'd1;\n        end", "end", "a_o_head", 34),
    ("o-place", "r1_a = t_base[r1_t] + BB'(r1_i);", "r1_a = t_base[r1_t] - BB'(r1_i);", "a_o_data", 34),
    ("o-checked", "spoiled <= spoiled || k_err;", "spoiled <= 1'b0;", "a_o_checked", 34),
    ("o-session", "r1_d[31:16] == session && ", "", "a_o_checked", 34),
    ("crc", "wire           v_good = !spoiled && crc_advance(m_s) == m_u;", "wire           v_good = !spoiled;", "a_crc", 32),
    ("head-msg", "+ 24'(m_n) + 24'd1;", "+ 24'(m_n);", "a_head_msg", 40),
    ("crc-step", "m_s <= crc_advance(m_s) ^ k_b;", "m_s <= crc_advance(m_s ^ k_b);", "a_crc_step", 32),
    ("crc-start", "m_s <= 32'hFFFF_FFFF; m_u", "m_s <= 32'd0; m_u", "a_crc_start", 30),
    ("crc-hold", "assign k_en = !verify && cf_room;", "assign k_en = cf_room;", "a_crc_hold", 32),
    ("o-stable", ": o_v && !o_ready);", ": 1'b0);", "a_o_stable", 36),
    ("cred-stable", "if (cred_v && cred_pronto) begin cr_n", "if (cred_v) begin cr_n", "a_cred_stable", 34),
    ("cleared", "d_v <= 1'b0; x_v <= 1'b0; o_v <= 1'b0; r <= '0;", "d_v <= 1'b0; x_v <= 1'b0; r <= '0;", "a_cleared", 36),
    ("cred-over", "x_q[140:136] != 0 && cr_n != 0 :", "1'b0 :", "a_cred_over", 36),
    ("cred", "cr_l <= {16'd0, cr_l[15:1]};", "", "a_cred", 36),
    ("cred-all", "cr_n <= x_q[140:136]; cr_l", "cr_n <= {1'b0, x_q[139:136]}; cr_l", "a_cred_all", 36)]:
    fault("recv-ind8", _name, R, _old, _new, _exp, mode="bmc", depth=_depth, engine=BMC)

for _name, _old, _new, _exp in [
    ("o-again", "if (o_ready) o_v <= 1'b0;", "", "a_o_once"),
    ("x-again", "x_v <= d_v; x_header <= d_header;", "x_v <= d_v || x_v; x_header <= d_header;", "a_x_once"),
    ("r-again", "d_rest <= d_rest - 1'b1; r <= r + 1'b1; end", "d_rest <= d_rest - 1'b1; r <= r + (BB+1)'(!d_header); end", "a_r_on"),
    ("cred-again", "begin cr_n <= cr_n - 5'd1; cr_l", "begin cr_n <= cr_n - 5'(cr_n != 5'd1); cr_l", "a_cred_count"),
    ("rresp", "e_rresp <= !rst && m_rvalid && m_rresp != 2'd0;", "e_rresp <= !rst && m_rvalid && m_rlast && m_rresp != 2'd0;", "a_e_rresp"),
    ("bell-error", "head_to[who(3'(i), me)] <= g_c[i][47:24]; else e_bell <= 1'b1;", "head_to[who(3'(i), me)] <= g_c[i][47:24];", "a_e_bell"),
    ("stuck", "if (how_long[p] == 2'd2) e_stuck <= 1'b1;", "if (how_long[p] == 2'd3) e_stuck <= 1'b1;", "a_e_stuck"),
    ("stuck-soon", "if (how_long[p] == 2'd2) e_stuck <= 1'b1;", "if (how_long[p] == 2'd1) e_stuck <= 1'b1;", "a_e_stuck_only"),
    ("n-line", "n_line <= !clear && x_v && !x_header && moves;", "n_line <= !clear && x_v && !x_header;", "a_n_line"),
    ("n-message", "n_message <= 1'b1; moves_on[v_p] <= 1'b1;", "n_message <= v_last; moves_on[v_p] <= 1'b1;", "a_n_message"),
    ("n-reread", "ep_now[v_p] <= !ep_now[v_p]; n_reread <= 1'b1;", "ep_now[v_p] <= !ep_now[v_p]; n_reread <= v_last;", "a_n_reread")]:
    fault("recv-more", _name, R, _old, _new, _exp, mode="bmc", depth=40, engine=BMC)

job("exchange-ind", top="exchange_ind", files=[X + "fnxs_exchange.sv", P + "exchange_stubs.sv", P + "exchange_ind.sv"], read="read_slang --threads 1 --top exchange_ind", mode="prove", stubs=True,
    depth=2, engine="smtbmc --keep-going bitwuzla")
E = "fnxs_exchange.sv"
for _name, _old, _new, _exp in [
    ("room", "l_room <= on && (lw - lr) < (LL+1)'((1 << LL) - 4);", "l_room <= on;", "a_q_room"),
    ("which", "lw != lr ? lf[lr[LL-1:0]]", "lw != lr ? lf[lw[LL-1:0]]", "a_rx_self"),
    ("stable", "wire rx_free = !rx_v || rx_pronto;", "wire rx_free = 1'b1;", "a_rx_stable"),
    ("lost", "rx_v <= lw != lr || o_v;", "rx_v <= lw != lr;", "a_rx_from"),
    ("mixed", "{o_run, o_lot, o_k,", "{o_lot, o_run, o_k,", "a_rx_o"),
    ("two", "assign o_ready = rx_free && lw == lr;", "assign o_ready = rx_free;", "a_one"),
    ("first", "assign o_ready = rx_free && lw == lr;", "assign o_ready = rx_free && !l_takes || rx_free && o_last;", "a_self_first"),
    ("off", "begin rx_v <= 1'b0; cred_v <= 1'b0; end", "cred_v <= 1'b0;", "a_off"),
    ("mine", "wire           tx_self = tx_a == {5'd0, me};", "wire           tx_self = tx_a[2:0] == me;", "a_tx"),
    ("not-ready", ".tx_v(tx_v && tx_pronto)", ".tx_v(tx_v)", "a_tx_no"),
    ("cr-two", ".cred_pronto(!cr_local)", ".cred_pronto(1'b1)", "a_cr_one"),
    ("cr-lost", "cred_v <= cr_local || rc_v;", "cred_v <= rc_v;", "a_cr_out"),
    ("cr-swap", "cred_lotto <= cr_local ? cr_lotto : rc_lot;", "cred_lotto <= rc_v ? rc_lot : cr_lotto;", "a_cr_mine"),
    ("cr-other", "cred_lotto <= cr_local ? cr_lotto : rc_lot;", "cred_lotto <= cr_lotto;", "a_cr_rc"),
    ("cr-early", "assign cr_pronto = on && (cr_self || m_cr_ready);", "assign cr_pronto = on;", "a_cr_send"),
    ("cr-both", ".cr_v(cr_v && !cr_self)", ".cr_v(cr_v)", "a_cr_no"),
    ("on-early", "(write && !always_ok && on) || (turn_on && !stopped)", "(write && !always_ok && on)", "a_on_clean"),
    ("on-dirty", "if (turn_on) begin errors <= '0; counters <= '0; end", "if (turn_on) errors <= '0;", "a_on_zero"),
    ("off-alone", "on <= c_wd[0];", "on <= c_wd[0] && !c_wd[1];", "a_off_asked"),
    ("stopped", "!turn_on && quiet_m && quiet_r;", "!turn_on && quiet_m;", "a_stopped"),
    ("moves", "(write && !always_ok && on) || (turn_on && !stopped)", "(turn_on && !stopped)", "a_cfg"),
    ("self-part", "active = active_r; active[{1'b0, me}] = 1'b0;", "active = active_r;", "a_not_me"),
    ("err-lost", "| events_e | {6'd0, refused};", "| (events_e & 7'h3F) | {6'd0, refused};", "a_err"),
    ("err0", "| events_e | {6'd0, refused};", "| events_e;", "a_err0"),
    ("count", "counters[i] <= counters[i] + 32'd1;", "counters[i] <= counters[i] + 32'd2;", "a_count"),
    ("size", "assign m_awsize = 3'd6;", "assign m_awsize = 3'd5;", "a_bus"),
    ("read", "3'd3: c_rd <= ring_read[c_p][63:32];", "3'd3: c_rd <= ring_write[c_p][63:32];", "a_read"),
    ("r0", "c_rd <= 32'h464E_5853;", "c_rd <= 32'h464E_5854;", "a_r0"), ("r1", "7'd1: c_rd <= 32'd1;", "7'd1: c_rd <= 32'd2;", "a_r1"),
    ("r2", "c_rd <= {31'd0, on};", "c_rd <= {31'd0, stopped};", "a_r2"), ("r3", "{29'd0, idle, stopped, on}", "{29'd0, stopped, idle, on}", "a_r3"),
    ("r4", "c_rd <= {25'd0, errors};", "c_rd <= {25'd0, errors | events_e};", "a_r4"), ("rc", "c_rd <= counters[c_addr[2:0]];", "c_rd <= counters[0];", "a_rc")]:
    fault("exchange-ind", _name, E, _old, _new, _exp, mode="bmc", depth=22, engine=BMC)

JOBS.append({**[j for j in JOBS if j["name"] == "exchange-ind"][0], "name": "exchange-ind-cover", "mode": "cover", "depth": 24, "engine": BMC, "defs": {"COVER": 1}, "without": ["a_*", "i_*"]})
SEV = dict(top="send_ev", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_ev.sv"], read="read_slang --threads 1 --top send_ev")
job("send-ev", **SEV, mode="prove", depth=4, engine=BMC)
job("send-w-free", **SEV, defs={"STALL": 1}, mode="bmc", depth=30, engine=BMC)          # from the reset: the first address is never taken
job("send-w-cover", **SEV, defs={"STALL": 1}, without=["a_*"], mode="cover", depth=30, engine=BMC)
fault("send-ev", "bresp", S, "e_bresp <= m_bvalid && m_bresp != 2'd0;", "e_bresp <= m_bvalid && m_bresp == 2'd3;", "a_e_bresp", mode="bmc", depth=5, engine=BMC)
fault("send-ev", "n-line", S, "n_line <= buf_en && !clear;", "n_line <= g_line && !clear;", "a_n_line", mode="bmc", depth=26, engine=BMC)
fault("send-ev", "n-bell", S, "n_bell <= 1'b1;", "n_bell <= again[e_p];", "a_n_bell", mode="bmc", depth=12, engine=BMC)
fault("send-ev", "head-quarter", S, "to_ring <= to_ring | (head_behind & active);", "", "a_head_asked", mode="bmc", depth=8, engine=BMC)
fault("send-w-free", "w-waits", S, "if (!g_v || (moves && g_last)) begin\n        g_v <= fw != fr;", "if (!g_v || (moves && g_last)) begin\n        g_v <= fw != fr && !m_awvalid;", "a_w_free", mode="bmc", depth=30, engine=BMC)
job("send-again", top="send_again", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_again.sv"], read="read_slang --threads 1 --top send_again", mode="prove", depth=2, engine=BMC)

# ================================================================ the core v4: raccolta
C4 = "core-v4/rtl/"
RAC = dict(top="raccolta_props", files=[C4 + "fnx4_raccolta.sv", P + "raccolta_props.sv"], read="read_slang --threads 1 --top raccolta_props")
job("raccolta-bmc", **RAC, mode="bmc", depth=12, engine="abc bmc3", timeout=1800)
job("raccolta-ind", **dict(RAC, read=RAC["read"] + " -GDT=2"), regs=True, defs={"IND": 1}, mode="prove", depth=2, engine="smtbmc yices")      # ind.py raccolta-ind -k 1 -s yices: for any number of cycles
job("raccolta-cover", **RAC, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=30, engine=BMC, timeout=3600)
CON = dict(top="consegna_props", files=[C4 + "fnx4_consegna.sv", P + "consegna_props.sv"], read="read_slang --threads 1 --top consegna_props")
job("consegna-bmc", **CON, mode="bmc", depth=12, engine="abc bmc3", timeout=1800)
job("consegna-go", **CON, defs={"TW": 15, "TC": 2}, only=["a_t_leave", "a_t_credit"], mode="bmc", depth=16, engine="abc bmc3", timeout=1500)     # it does not block
job("consegna-ind", **dict(CON, read=CON["read"] + " -GDT=2"), regs=True, defs={"IND": 1, "TW": 15, "TC": 2}, mode="prove", depth=2, engine="smtbmc yices")      # ind.py consegna-ind -k 1 -s yices: for any number of cycles
job("consegna-cover", **CON, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=30, engine=BMC, timeout=3600)
PAS = dict(top="passo_props", files=[C4 + "fnx4_passo.sv", P + "passo_props.sv"], read="read_slang --threads 1 --top passo_props")
PA3 = dict(PAS, read=PAS["read"] + " -GDP=3")        # DP = 3 is the value of the real machine (core-v4-shell/rtl/fnx4_per_cl.sv)
job("passo-bmc", **PA3, mode="bmc", depth=16, engine="abc bmc3", timeout=1500)
job("passo-ind", **PA3, regs=True, defs={"IND": 1}, mode="prove", depth=2, engine="smtbmc yices")       # ind.py passo-ind -k 1 -s yices: for any number of cycles, with what is always true inside
job("passo-ind-big", **dict(PAS, read=PAS["read"] + " -GDP=3 -GL=14 -GHMAX=6"), regs=True, defs={"IND": 1}, mode="prove", depth=2, engine="smtbmc yices")      # L = 14 as in the real machine, a larger grid
job("passo-cover", **PA3, defs={"COVER": 1, "SHORT": 1}, without=["a_*"], mode="cover", depth=40, engine="smtbmc yices", timeout=3600)

# the loading of the tables, with every input free
for _m in ("raccolta", "consegna", "passo"):
    job("load-" + _m, top="load_" + _m, files=[C4 + f"fnx4_{_m}.sv", P + "load_props.sv"], read=f"read_slang --threads 1 --top load_{_m}", regs=True, mode="prove", depth=2, engine="smtbmc yices")

# faults of the three modules of the core v4: (job, file, [(name, text, broken text, property, depth)])
for _job, _file, _list in [
    ("raccolta-bmc", "fnx4_raccolta.sv", [
        ("when", "(rel == 0 && ta > p_quando)", "(rel == 0 && ta >= p_quando)", "a_when", 8),
        ("step", "if (parte && finale) kw <= kw + 1;", "if (parte) kw <= kw + 1;", "a_step", 10),
        ("lag", "- ((parte && finale) ? 3'sd1 : 3'sd0);", ";", "a_lag", 14),
        ("stable", "wire  scorre = !tx_v || tx_pronto;", "wire  scorre = 1'b1;", "a_stable", 12),
        ("row", "wire  ultima_r = (riga + 1'b1) ==", "wire  ultima_r = riga ==", "a_row", 12),
        ("lot", "tx_lotto <= d_capo[fl_lotto][23:8];", "tx_lotto <= 16'(fl_lotto);", "a_lot", 12),
        ("real", "wire  c_e = fw != fr;", "wire  c_e = 1'b1;", "a_real", 8),
        ("k", "{corsa, b_k, b_inizio, b_lotto}", "{corsa, kw, b_inizio, b_lotto}", "a_k", 14),
        ("word", "? testa[DT][p.corsie", "? x_testa[p.corsie", "a_word", 14),
        ("word-row", "b_ind <= inizio[a_lotto] + HB'(a_riga);", "b_ind <= inizio[a_lotto];", "a_word", 14),
        ("pops", " && pu[45 + 18*i]) togli", ") togli", "a_pops", 10),
        ("empty", "&& !in_viaggio && !a_v && !b_v;", "&& !in_viaggio && !a_v;", "a_empty", 12),
        ("empty-or", "(rel == 0 && ta == 0)", "(rel == 0 || ta == 0)", "a_vuota", 12),       # three of the automatic faults (mutants.py): nothing saw them
        ("empty-rel", "(rel == 0 && ta == 0)", "(rel != 0 && ta == 0)", "a_vuota", 12),
        ("empty-ta", "(rel == 0 && ta == 0)", "(rel == 0 && ta != 0)", "a_vuota", 12),
        ("run-number", "tx_corsa <= ft[LB+HB+32 +: 16];", "tx_corsa <= corsa;", "a_k", 16),
        ("none", "assign vuota = (n_passi == 0 || (rel == 0 && ta == 0))", "assign vuota = ((rel == 0 && ta == 0))", "a_none", 8),
        ("part-lot", "assign partito_l = b_lotto;", "assign partito_l = '0;", "a_part", 14),
        ("go", "(rel == 0 && ta > p_quando)", "(rel == 0 && ta > p_quando + 16'd1)", "a_go", 10),
        ("part", "a_v <= p.v && !rst;", "a_v <= p.v && p.riga == 0 && !rst;", "a_part", 14),
        ("out", "wire  c_e = fw != fr;", "wire  c_e = 1'b0;", "a_out", 14)]),
    ("consegna-bmc", "fnx4_consegna.sv", [
        ("exit-real", "assign ce[i] = quanti[i] != 0;", "assign ce[i] = 1'b1;", "a_exit_real", 10),
        ("whole", "wire i_fine = i_v && i_ultima;", "wire i_fine = i_v;", "a_whole", 12),
        ("enters", "(d_k == 1 && s_tipo != T_STATO);", "(d_k == 1);", "a_enters", 14),
        ("enters-state", "wire cambiato = stato != stato_q || j_su_q;", "wire cambiato = j_su_q;", "a_enters", 14),
        ("thrown", "wire butta = decide && !nuova && vecchia;", "wire butta = decide && vecchia;", "a_thrown", 12),
        ("one-way", "wire entra = decide && !nuova && !vecchia && aperto;", "wire entra = decide && !nuova && aperto;", "a_one_way", 12),
        ("word", "c_copia <= sc[0] ^ (s_tipo == T_STATO);", "c_copia <= sc[0];", "a_word", 18),
        ("ready", "assign pronto_stato = ef.stato;", "assign pronto_stato = 1'b0;", "a_ready", 18),
        ("ends", "assign pronto_v = ef.v && ef.ultimo && !ef.ferm;", "assign pronto_v = ef.v && !ef.ferm;", "a_ends", 18),
        ("stop", "{e2.ferm ? 5'd0 : e2_par[i], 4'b0}", "{e2_par[i], 4'b0}", "a_stop", 18),
        ("quiet", "assign ferma = fase != CONSEGNA && !scrive && !entra;", "assign ferma = fase != CONSEGNA && !entra;", "a_quiet", 20),
        ("only", "e2_cv[i] <= e1.v && !e1.ferm && !e1.vuoto && pu[10 + 28*i];", "e2_cv[i] <= e1.v && !e1.ferm && !e1.vuoto;", "a_only", 18),
        ("cr-owed", "wire [2:0] su = {2'b0, butta && sl", "wire [2:0] su = {2'b0, esce && sl", "a_cr_owed", 18),
        ("cr-known", "cr_lotto <= d_capo[cc[LB-1:0]][23:8];", "cr_lotto <= d_capo[sl][23:8];", "a_cr_known", 18),
        ("cr-stable", "else if (!cr_v || cr_pronto) begin\n      cr_v", "else begin\n      cr_v", "a_cr_stable", 18),
        ("places", "assign e_arrivo = i_fine && quanti[i_l] == q_max;", "assign e_arrivo = i_fine && quanti[i_l] + 3'd1 == q_max;", "a_places", 12)]),
    ("passo-bmc", "fnx4_passo.sv", [
        ("state", "wire via = stato == CORSA && (", "wire via = stato != FERMO && (", "a_state", 12),
        ("order", "t <= via_fine ? '0 : t + 1'b1;", "t <= t + 1'b1;", "a_order", 16),
        ("arrived", "|| (pronti[lv] != 0);", "|| 1'b1;", "a_arrived", 20),
        ("arrived-once", "pr_giu = prende && lv", "pr_giu = 1'b0 && lv", "a_arrived", 24),
        ("credit", "occupati[lv] < q_max;", "occupati[lv] <= q_max;", "a_credit", 22),
        ("pause", "(HMAX > 1) ? HMAX - 1 : 0;", "0;", "a_pause", 16),
        ("fine", "wire via_fine = via && t", "wire via_fine = t", "a_fine", 14),
        ("close", "(!ha_fermata || f_v[j[0]]);", "1'b1;", "a_close", 16),
        ("word", "parola <= f_w[j[0]];", "parola <= f_w[!j[0]];", "a_word", 18),
        ("end", "(n_corsa + 1 == n_vcycle);", "(n_corsa == n_vcycle);", "a_end", 18),
        ("drained", "&& cons_ferma && attesi == 0)", "&& cons_ferma)", "a_drained", 28),
        ("ap", "if (j_ap_su) j_ap <= j_ap + 1;", "", "a_ap", 24),
        ("ready", "else if (p_cnt != 0) p_cnt <= p_cnt - 1'b1;", "", "a_ready", 30),
        ("active", "attivo <= attivo_d;", "attivo <= av_d;", "a_active", 14),
        ("delay", "r_via[(DP > 1 ? DP : 2) - 2]);", "r_via[DP - 1]);", "a_delay", 14),
        ("land", "assign atterra = r_via[D-1];", "assign atterra = r_via[D-2];", "a_land", 18),
        ("ready-next", "wire blocca = agenda_c && avanti == 2'd0 && voce[15:0] == t;", "wire blocca = agenda_c && (avanti == 2'd0 && voce[15:0] == t || avanti == 2'd1 && !da_chiudere && e_ingresso && !lib_attesa);", "a_ready", 34),
        ("stops", "else if (racc_vuota && cons_ferma && attesi == 0) stato <= FERMO;", "else if (1'b0) stato <= FERMO;", "a_stops", 34),
        ("starts", "pcnt == 16'(NPREP - 3);", "pcnt == 16'(NPREP - 2);", "a_starts", 12),
        ("on", "assign attivo_d = !rst && (stato != FERMO || avvio);", "assign attivo_d = !rst && stato != FERMO;", "a_on", 10),
        ("numbers", "fatti <= fatti + 1;", "fatti <= fatti + 2;", "a_numbers", 16),
        ("ready-close", "(!ha_fermata || f_v[j[0]]);", "(!ha_fermata || f_v[j[0]]) && !(agenda_c && avanti == 2'd0 && voce[15:0] == t);", "a_ready", 34),
        ("starts-short", "localparam int NPREP = 4;", "localparam int NPREP = 3;", "a_starts", 12),
        ("zero", "t <= '0; parola <= '0; pcnt", "t <= '0; parola <= '1; pcnt", "a_zero", 10),
        ("host-j", "j <= j_wd; j_ap <= j_wd;", "j <= j_wd + 1; j_ap <= j_wd + 1;", "a_host_j", 8),
        ("host-j-off", "if (j_we) begin", "if (1'b0) begin", "a_host_j", 8)]),
    ("load-raccolta", "fnx4_raccolta.sv", [
        ("step", "tr[tr_wa[2 +: RB]] <= tr_wd;", "tr[tr_wa[2 +: RB]] <= {tr_wd[62:0], tr_wd[63]};", "a_step", 6),
        ("shape", "if (dp_we && !dp_wa[0]) d_forma", "if (dp_we) d_forma", "a_shape", 6),
        ("head", "if (dp_we && dp_wa[0]) d_capo", "if (dp_we) d_capo", "a_head", 6),
        ("again", "inizio[dp_wa[LB:1]] <= dp_wd[HB-1:0]; end", "end", "a_again", 6)]),
    ("load-consegna", "fnx4_consegna.sv", [
        ("step", "if (tc_we && tc_wa[1:0] == 2'(i))", "if (tc_we)", "a_step", 6),
        ("shape", "if (da_we && !da_wa[0]) d_forma", "if (da_we) d_forma", "a_shape", 6),
        ("head", "if (da_we && da_wa[0]) d_capo", "if (da_we) d_capo", "a_head", 6),
        ("again-r", "r_copia[da_wa[LB:1]] <= '0;", "r_copia[da_wa[LB:1]] <= '1;", "a_again", 6),       # two of the automatic faults (mutants.py) which the other proofs do not see
        ("again-w", "w_copia[da_wa[LB:1]] <= '0;", "w_copia[da_wa[LB:1]] <= '1;", "a_again", 6)]),
    ("load-passo", "fnx4_passo.sv", [
        ("entry", "if (ag_we) ag[ag_wa] <= ag_wd;", "if (ag_we && !avvio) ag[ag_wa] <= ag_wd;", "a_entry", 6)])]:
    for _name, _old, _new, _exp, _depth in _list:
        fault(_job, _name, _file, _old, _new, _exp, depth=_depth, engine="smtbmc yices")
fault("consegna-go", "leave", "fnx4_consegna.sv", "assign ce[i] = quanti[i] != 0;", "assign ce[i] = quanti[i] > 3'd1;", "a_t_leave", depth=26, engine="smtbmc yices")
fault("consegna-go", "credit", "fnx4_consegna.sv", "cr_v <= cc[LB];", "cr_v <= 1'b0;", "a_t_credit", depth=20, engine="smtbmc yices")
fault("consegna-bmc", "word-row", "fnx4_consegna.sv", "HB'(pu[9:0]));", "HB'(0));", "a_word", depth=16, options="skip 15\n", engine="smtbmc --nopresat bitwuzla")

# faults made by mutants.py
if "FV_MUTANTS" in __import__("os").environ:
    import json as _json
    _new = _json.loads(open(__import__("os").environ["FV_MUTANTS"]).read())
    FAULTS += _new
    JOBS += [dict([j for j in JOBS if j["name"] == f["job"]][0], name=f"{f['job']}-{f['name']}", copy={f["file"]: [(f["old"], f["new"])]}) for f in _new]
