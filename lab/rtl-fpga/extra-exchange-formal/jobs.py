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
job("send-ind", **IND, depth=2, engine="smtbmc --keep-going bitwuzla")

RIND = dict(top="recv_ind", files=[X + "fnxs_crc.svh", X + "fnxs_receive.sv", P + "recv_ind.sv"], read="read_slang --threads 1 --top recv_ind", mode="prove")
job("recv-ind", **RIND, depth=2, engine="smtbmc --keep-going bitwuzla")
job("recv-ind8", **RIND, defs={"NID": 8}, depth=2, engine="smtbmc --keep-going bitwuzla")    # 8 reads of lines in flight instead of 24

job("exchange-ind", top="exchange_ind", files=[X + "fnxs_exchange.sv", P + "exchange_stubs.sv", P + "exchange_ind.sv"], read="read_slang --threads 1 --top exchange_ind", mode="prove", stubs=True,
    depth=2, engine="smtbmc --keep-going bitwuzla")
