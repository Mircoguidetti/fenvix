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
SEND = dict(top="send_props", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_props.sv"])
job("send-bmc", **SEND, mode="bmc", depth=25, engine=BMC)
job("send-cover", **SEND, mode="cover", depth=40, engine=BMC)

IND = dict(top="send_ind", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_ind.sv"], read="read_slang --threads 1 --top send_ind", mode="prove")
job("send-ind-cover", **dict(IND, mode="cover"), defs={"COVER": 1}, without=["a_*", "i_*"], depth=26, engine=BMC)
job("send-ind", **IND, depth=2, engine="smtbmc --keep-going bitwuzla")

RIND = dict(top="recv_ind", files=[X + "fnxs_crc.svh", X + "fnxs_receive.sv", P + "recv_ind.sv"], read="read_slang --threads 1 --top recv_ind", mode="prove",
            uses={"i_hd2": ["i_pc0"], "i_hd3": ["i_pc0", "pl.i_cf1", "i_hd2"], "i_ld": ["i_hd1", "i_hd2", "i_hd3"], "i_hc2": ["i_hp1", "i_hp2"]})
job("recv-ind-cover", **dict(RIND, mode="cover"), defs={"COVER": 1}, without=["a_*", "i_*"], depth=34, engine=BMC)
job("recv-ind", **RIND, depth=2, engine="smtbmc --keep-going bitwuzla")
job("recv-ind8", **RIND, defs={"NID": 8}, depth=2, engine="smtbmc --keep-going bitwuzla")    # 8 reads of lines in flight instead of 24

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

RT = dict(top="recv_time", files=[X + "fnxs_crc.svh", X + "fnxs_receive.sv", P + "recv_time.sv"], read="read_slang --threads 1 --top recv_time")
job("recv-time", **RT, mode="bmc", depth=75, options="skip 72\n", only=["a_all_out"], engine="smtbmc --nopresat bitwuzla", timeout=3600)
job("recv-clean", **RT, mode="bmc", depth=30, only=["a_clean"], engine="smtbmc --nopresat bitwuzla", timeout=3600)
job("recv-tcover", **RT, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=73, engine=BMC, timeout=3600)
JOBS.append({**[j for j in JOBS if j["name"] == "exchange-ind"][0], "name": "exchange-ind-cover", "mode": "cover", "depth": 24, "engine": BMC, "defs": {"COVER": 1}, "without": ["a_*", "i_*"]})
job("send-again", top="send_again", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_again.sv"], read="read_slang --threads 1 --top send_again", mode="prove", depth=2, engine=BMC)
ST = dict(top="send_time", files=[X + "fnxs_crc.svh", X + "fnxs_send.sv", P + "send_time.sv"], read="read_slang --threads 1 --top send_time")
job("send-time", **ST, mode="bmc", depth=82, options="skip 81\n", engine="smtbmc --nopresat bitwuzla", timeout=3600)
job("send-tcover", **ST, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=80, engine="smtbmc --nopresat bitwuzla", timeout=3600)

# ================================================================ the core v4: raccolta
C4 = "core-v4/rtl/"
RAC = dict(top="raccolta_props", files=[C4 + "fnx4_raccolta.sv", P + "raccolta_props.sv"], read="read_slang --threads 1 --top raccolta_props")
job("raccolta-bmc", **RAC, mode="bmc", depth=20, engine="smtbmc yices")
job("raccolta-cover", **RAC, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=30, engine=BMC)
CON = dict(top="consegna_props", files=[C4 + "fnx4_consegna.sv", P + "consegna_props.sv"], read="read_slang --threads 1 --top consegna_props")
job("consegna-bmc", **CON, mode="bmc", depth=20, engine="smtbmc yices")
job("consegna-cover", **CON, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=30, engine=BMC)
PAS = dict(top="passo_props", files=[C4 + "fnx4_passo.sv", P + "passo_props.sv"], read="read_slang --threads 1 --top passo_props")
job("passo-bmc", **PAS, mode="bmc", depth=30, engine="smtbmc yices")
job("passo-cover", **PAS, defs={"COVER": 1}, without=["a_*"], mode="cover", depth=30, engine="smtbmc yices")
