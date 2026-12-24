"""How each chip of chips.tsv is built and driven. Paths are inside CHIPS (default /home/claude/chips), filled by fetch.sh.

files: sources in order; folders: where Verilator looks for modules and includes (-y, -I); flags: other options of Verilator;
clocks: port -> (period, phase) in ticks, the second and third follow RULES.md; resets: port -> active level; instr: ports that get valid RISC-V instructions;
fixed: inputs that are not random, each with a reason in `why`; bias: input -> chance of being 1, for handshakes and rare events."""
import re


import os

HERE = os.path.dirname(os.path.abspath(__file__))
CLOCK, SECOND, THIRD = (2, 0), (6, 1), (10, 3)
P = "ibex/vendor/lowrisc_ip/ip"

def ternip_v(text):
    """Yosys has no functions with real numbers: the table of the sigmoid (sig_pkg.sv, model 2, exponent -8, 16 fraction bits) is computed here"""
    text = re.sub(r"\n\tfunction automatic (real|signed \[31:0\] sig_pkg_sigmoid_segment_right_shift_amount|signed \[63:0\] ternip_pkg_real2fixed_point)\b.*?\n\tendfunction", "", text, flags=re.S)
    rows = []
    for i, (bound, intercept, slope) in enumerate([(-1.652934, 0.242793, 0.060169), (1.652934, 0.5, 0.215776), (4.035162, 0.757207, 0.060169)]):
        shift = next(k for k in range(32) if slope * 2 ** k >= 1)
        rows.append(f"{i}: sig_pkg_sigmoid_segment = {{64'd{round(bound * 256) % 2 ** 64}, 64'd{round(intercept * 256)}, 64'd{round(slope * 65536)}, 32'd{shift}}};")
    return re.sub(r"\n\t\tsig_pkg_sigmoid_segment = \{.*?\};", lambda _: "\n\t\tcase (index)\n" + "\n".join(rows) + "\n default: sig_pkg_sigmoid_segment = 224'd0;\n endcase", text, count=1)


CHIPS = {
    "sha3": dict(top="Sha3BlackBox", files=["sha3/src/main/resources/vsrc/Sha3BlackBox.v"], folders=[], clocks={"clock": CLOCK}, resets={"reset": 1}),
    "openspike": dict(top="accelerator", files=["openspike/openlane/src/accelerator.v"], folders=["openspike/openlane/src"], clocks={"clk": CLOCK}, resets={"reset": 1}),
    "picorv32": dict(top="top_large", files=["picorv32/scripts/vivado/synth_area_top.v", "picorv32/picorv32.v"], folders=[], clocks={"clk": CLOCK}, resets={"resetn": 0}, instr=["mem_rdata"]),
    "rocket64": dict(top="FnxRocketTop", files=["rocket64/top.sv"], folders=[], clocks={"clock": CLOCK}, resets={"reset": 1}, flags=["+define+SYNTHESIS"]),
    "gemmini": dict(top="FnxRocketTop", files=["gemmini/top.sv"], folders=[], clocks={"clock": CLOCK}, resets={"reset": 1}, flags=["+define+SYNTHESIS"]),
    "snitch": dict(top="snitch_cluster_wrapper", patch=[("typedef shortint unsigned SU;", ""), ("SU'(", "16'("), ("always_comb begin\n      import snitch_riscv_instr::*;", "import snitch_riscv_instr::*;\n    always_comb begin"), ("      default:         '0\n", ""), ("atomic_id:       atomic_id,", "atomic_id:       atomic_id"), ("($bits(_addr)  + $bits(strobe_width))'(_addr)", "_addr")], files=[], folders=[], list=("snitch/sources.f", "snitch"), skip=["pad_functional.sv"], flags=["+define+SYNTHESIS"], clocks={"clk_i": CLOCK}, resets={"rst_ni": 0}, sample=8, limit=3400, only_registers=True),
    "blackparrot": dict(top="bp_unicore", patch=[("\n`BSG_VIVADO_SYNTH_FAILS", "")], patch_include=[("bp_common_rv64_csr_defines.svh", "    begin : creg_", "    if (1) begin : creg_")], files=[], folders=[], list=("blackparrot/bp_top/flist.vcs", "blackparrot"), clocks={"clk_i": CLOCK, "rt_clk_i": SECOND}, resets={"reset_i": 1}, sample=8, limit=3400, only_registers=True),
    "serv": dict(top="serv_rf_top", files=["serv/rtl/serv_rf_top.v"], folders=["serv/rtl"], clocks={"clk": CLOCK}, resets={"i_rst": 1}, instr=["i_ibus_rdt"]),
    "i2c": dict(top="i2c_master_top", files=["i2c/rtl/verilog/i2c_master_top.v"], folders=["i2c/rtl/verilog"], clocks={"wb_clk_i": CLOCK}, resets={"wb_rst_i": 1, "arst_i": 1}),
    "ethernet": dict(top="eth_mac_1g", files=["verilog-ethernet/rtl/eth_mac_1g.v"], folders=["verilog-ethernet/rtl"], clocks={"rx_clk": CLOCK, "tx_clk": SECOND}, resets={"rx_rst": 1, "tx_rst": 1}),
    "ue-riscv": dict(top="riscv_core", files=["ue-riscv/core/riscv/riscv_core.v"], folders=["ue-riscv/core/riscv"], clocks={"clk_i": CLOCK}, resets={"rst_i": 1}, instr=["mem_i_inst_i"]),
    "biriscv": dict(top="riscv_core", files=["biriscv/src/core/riscv_core.v"], folders=["biriscv/src/core"], clocks={"clk_i": CLOCK}, resets={"rst_i": 1}, instr=["mem_i_inst_i"]),
    "darkriscv": dict(top="darkriscv", files=["darkriscv/rtl/darkriscv.v"], folders=["darkriscv/rtl"], clocks={"CLK": CLOCK}, resets={"RES": 1}, instr=["IDATA"]),
    "tinyriscv": dict(top="tinyriscv", files=["tinyriscv/rtl/utils/gen_dff.v", "tinyriscv/rtl/core/tinyriscv.v"], folders=["tinyriscv/rtl/core", "tinyriscv/rtl/utils"], clocks={"clk": CLOCK}, resets={"rst": 0}, instr=["rib_pc_data_i"]),
    "femtorv": dict(top="FemtoRV32", files=["learn-fpga/FemtoRV/RTL/PROCESSOR/femtorv32_gracilis.v"], folders=[], clocks={"clk": CLOCK}, resets={"reset": 0}, instr=["mem_rdata"]),
    "zipcpu": dict(top="zipwb", files=["zipcpu/rtl/core/zipwb.v"], folders=["zipcpu/rtl/core", "zipcpu/rtl/ex"], clocks={"i_clk": CLOCK}, resets={"i_reset": 1}),
    "ibex": dict(top="ibex_top", files=[f"{P}/prim/rtl/prim_{x}_pkg.sv" for x in ("util", "mubi", "secded", "count", "cipher")] + [f"{P}/prim_generic/rtl/prim_pkg.sv", f"{P}/prim_generic/rtl/prim_ram_1p_pkg.sv"]
                 + ["ibex/rtl/ibex_pkg.sv", "ibex/rtl/ibex_cheriot_pkg.sv", "ibex/rtl/ibex_top.sv"],
                 folders=["ibex/rtl", f"{P}/prim/rtl", f"{P}/prim_generic/rtl", "ibex/vendor/lowrisc_ip/dv/sv/dv_utils", "ibex/vendor/pulp_common_cells/src"],
                 clocks={"clk_i": CLOCK}, resets={"rst_ni": 0}, instr=["instr_rdata_i"]),
    "cv32e40p": dict(top="cv32e40p_top", files=["cv32e40p/rtl/vendor/pulp_platform_fpnew/src/fpnew_pkg.sv", "cv32e40p/rtl/include/cv32e40p_apu_core_pkg.sv", "cv32e40p/rtl/include/cv32e40p_fpu_pkg.sv", "cv32e40p/rtl/include/cv32e40p_pkg.sv", "cv32e40p/rtl/cv32e40p_register_file_ff.sv",
                     "cv32e40p/bhv/cv32e40p_sim_clock_gate.sv", "cv32e40p/rtl/cv32e40p_top.sv"], folders=["cv32e40p/rtl", "cv32e40p/rtl/include"], clocks={"clk_i": CLOCK}, resets={"rst_ni": 0}, instr=["instr_rdata_i"]),
    "aes": dict(top="aes", files=["aes/src/rtl/aes.v"], folders=["aes/src/rtl"], clocks={"clk": CLOCK}, resets={"reset_n": 0}),
    "sha256": dict(top="sha256", files=["sha256/src/rtl/sha256.v"], folders=["sha256/src/rtl"], clocks={"clk": CLOCK}, resets={"reset_n": 0}),
    "axidma": dict(top="axidma", files=["wb2axip/rtl/axidma.v"], folders=["wb2axip/rtl"], clocks={"S_AXI_ACLK": CLOCK}, resets={"S_AXI_ARESETN": 0}),
    "ternip": dict(top="ternip_core", after_sv2v=ternip_v, files=["ternip/rtl/ternip_pkg.sv", HERE + "/ternip_config.sv", "ternip/rtl/math/sig_pkg.sv", "ternip/rtl/ternip_types.sv", "ternip/rtl/ternip/ternip_core.sv"],
                   folders=["ternip/rtl", "ternip/rtl/common", "ternip/rtl/fus", "ternip/rtl/math", *(f"blackparrot/external/basejump_stl/bsg_{x}" for x in ("misc", "dataflow", "mem"))],
                   clocks={"clk_i": CLOCK}, resets={"rst_ni": 0}, flags=["+define+TERNIP_CFG=fenvix_ternip::CONFIG", "+define+SYNTHESIS"], timing=True),
    "scr1": dict(top="scr1_top_axi", files=["scr1/src/core/scr1_core_top.sv", *(f"scr1/src/core/scr1_{x}.sv" for x in ("scu", "tapc", "tapc_shift_reg", "tapc_synchronizer", "dm", "dmi")), *(f"scr1/src/core/pipeline/scr1_{x}.sv" for x in ("pipe_hdu", "pipe_tdu", "ipic")), "scr1/src/core/primitives/scr1_reset_cells.sv", "scr1/src/top/scr1_top_axi.sv"], folders=["scr1/src/includes", "scr1/src/core/primitives/scr1_reset_cells.sv", "scr1/src/top", "scr1/src/core", "scr1/src/core/pipeline", "scr1/src/core/primitives"],
                 clocks={"clk": CLOCK, "rtc_clk": SECOND, "tck": THIRD}, resets={"pwrup_rst_n": 0, "rst_n": 0, "cpu_rst_n": 0, "trst_n": 0}, instr=["io_axi_imem_rdata"]),
    "hazard3": dict(top="hazard3_cpu_2port", files=["hazard3/hdl/hazard3_cpu_2port.v"], folders=["hazard3/hdl", "hazard3/hdl/arith"], clocks={"clk": CLOCK, "clk_always_on": CLOCK}, resets={"rst_n": 0}, instr=["i_hrdata"]),
    "mor1kx": dict(top="mor1kx", files=["mor1kx/rtl/verilog/mor1kx.v"], folders=["mor1kx/rtl/verilog"], clocks={"clk": CLOCK}, resets={"rst": 1}),
    "jpeg": dict(top="jpeg_core", files=["core_jpeg/src_v/jpeg_core.v"], folders=["core_jpeg/src_v"], clocks={"clk_i": CLOCK}, resets={"rst_i": 1}),
    "ethmac": dict(top="ethmac", files=["ethmac/rtl/verilog/ethmac.v"], folders=["ethmac/rtl/verilog"], clocks={"wb_clk_i": CLOCK, "mtx_clk_pad_i": SECOND, "mrx_clk_pad_i": THIRD}, resets={"wb_rst_i": 1}),
    "ravenoc": dict(top="ravenoc_wrapper", files=["bus_arch/amba_axi_pkg.sv", "ravenoc/src/include/ravenoc_pkg.sv", "ravenoc/src/router/router_if.sv", "ravenoc/src/ravenoc_wrapper.sv"],
                    folders=["ravenoc/src/include", "ravenoc/src", "ravenoc/src/ni", "ravenoc/src/router"], clocks={"clk_axi": CLOCK, "clk_noc": SECOND}, resets={"arst_axi": 1, "arst_noc": 1}, flags=["-Wno-ENUMVALUE"]),
    "ddr3": dict(top="ddr3_axi", files=["core_ddr3/src_v/ddr3_axi.v"], folders=["core_ddr3/src_v"], clocks={"clk_i": CLOCK}, resets={"rst_i": 1}),
    "sha512": dict(top="sha512", files=["sha512/src/rtl/sha512.v"], folders=["sha512/src/rtl"], clocks={"clk": CLOCK}, resets={"reset_n": 0}),
}

# Better inputs (rule 6): rare events stay rare, so that a chip gets past them. Everything is still random and different for every seed.
RARE = 0.004
for name, extra in {
    "serv": dict(bias={"i_timer_irq": RARE}),
    "ue-riscv": dict(bias={"intr_i": RARE, "mem_i_error_i": RARE, "mem_d_error_i": RARE}, fixed={"reset_vector_i": 0x80000000, "cpu_id_i": 0}),
    "biriscv": dict(bias={"intr_i": RARE, "mem_i_error_i": RARE, "mem_d_error_i": RARE}, fixed={"reset_vector_i": 0x80000000, "cpu_id_i": 0}),
    "darkriscv": dict(bias={"IBERR": RARE, "DBERR": RARE}, code="""  // the bus is big-endian; one instruction in 16 writes a supervisor register
  static const uint32_t csr[] = {0x100, 0x104, 0x105, 0x140, 0x141};
  t->IDATA = __builtin_bswap32(rnd() % 16 ? rv32() : csr[rnd() % 5] << 20 | (rnd() & 0xf8000) | 0x1073);"""),
    "tinyriscv": dict(bias={"jtag_reset_flag_i": RARE, "jtag_halt_flag_i": 0.02, "rib_hold_flag_i": 0.05, "int_i": RARE, "jtag_reg_we_i": 0.02}),
    "femtorv": dict(bias={"interrupt_request": RARE, "mem_rbusy": 0.3, "mem_wbusy": 0.3}),
    "zipcpu": dict(bias={"i_interrupt": 0.02, "i_halt": 0.02, "i_clear_cache": RARE, "i_dbg_we": 0.05, "i_wb_err": RARE}, fixed={"i_cpu_clken": 1}),
    "ibex": dict(bias={"instr_err_i": RARE, "data_err_i": RARE, "irq_software_i": RARE, "irq_timer_i": RARE, "irq_external_i": RARE, "irq_fast_i": RARE, "irq_nm_i": RARE, "debug_req_i": RARE},
                 fixed={"test_en_i": 0, "scan_rst_ni": 1, "cheriot_enable_i": 10, "cheriot_enable_shadow_i": 10, "cheriot_enable_cmp_i": 10, "fetch_enable_i": 5, "mcounteren_writable_i": 5, "boot_addr_i": 0x80000000,
                        "ram_cfg_icache_tag_i": 0, "ram_cfg_icache_data_i": 0}),
    "cv32e40p": dict(bias={"irq_i": RARE, "debug_req_i": RARE}, fixed={"pulp_clock_en_i": 1, "scan_cg_en_i": 0, "boot_addr_i": 0x80000000, "mtvec_addr_i": 0x80000100, "dm_halt_addr_i": 0x1A110800,
                                                                      "dm_exception_addr_i": 0x1A110808, "fetch_enable_i": 1}),
    "scr1": dict(fixed={"test_mode": 0, "test_rst_n": 1}, bias={"soft_irq": RARE, "irq_lines": RARE, "io_axi_imem_rresp": 0, "io_axi_imem_bresp": 0}),
    "hazard3": dict(bias={"i_hresp": RARE, "d_hresp": RARE, "irq": RARE, "soft_irq": RARE, "timer_irq": RARE, "dbg_req_halt": RARE, "dbg_req_halt_on_reset": 0.0, "dbg_req_resume": 0.2, "i_hready": 0.8, "d_hready": 0.8},
                    fixed={"pwrup_ack": 1, "unblock_in": 1, "fence_rdy": 1}),
    "ternip": dict(ticks=80000, reset_every=8000, before="static bool taken;", after="  taken = t->instruction_ready_o;", code="""  // instructions in the order the units want them: loads, row operations, root mean square, ternary product, store
  static int step = 0; static bool valid = false; static uint64_t held = 0;
  if (reset) { step = 0; valid = false; }
  else {
    if (valid && taken) { ++step; valid = false; }
    if (!valid && rnd() % 4) {
      const uint64_t fu[] = {1, 1, 2, 2, 4, 4, 4, 4, 3, 3, 3, 2, 1, 5}; const int p = step % 14;
      const uint64_t rms = p < 4 || p > 7 ? 0 : p - 3, product = p < 8 || p > 10 ? 0 : p - 7, store = p < 2 ? 1 : p == 12 ? 2 : 0;
      held = fu[p] << 55 | uint64_t(1 + rnd() % 7) << 51 | uint64_t(rnd() & 0xfff) << 39 | store << 37 | product << 35 | rms << 32 | (rnd() & 0xffffff80); valid = true;
      if (p == 5 || p == 6) held = (held & ~0xffffffffull) | 64;
    }
  }
  t->instruction_valid_i = valid; t->instruction_i = held;"""),
    "snitch": dict(before='#include "bus.h"\nstatic Axi<4, 48, 64, 5> narrow; static Axi<3, 48, 512, 1> big;', after="  narrow.ask(t->narrow_out_req_o); big.ask(t->wide_out_req_o);",
                   code="  narrow.answer(t->narrow_out_resp_i, reset, false, 0x10000000); big.answer(t->wide_out_resp_i, reset, false, 0x10000000);  t->msip_i = tick > 400 && tick < 440 ? 0x1ff : 0;  // the cores wait in their boot ROM for this interrupt, then jump to address 0",
                   ticks=50000, reset_every=1 << 30, fixed={n: 0 for n in ("debug_req_i", "meip_i", "mtip_i", "mxip_i", "hart_base_id_i", "cluster_base_addr_i", "cluster_base_offset_i", "clk_d2_bypass_i", "sram_cfg_tcdm_i",
                       "sram_cfg_icache_tag_i", "sram_cfg_icache_data_i", "narrow_in_req_i", "wide_in_req_i", "x_issue_resp_i", "x_issue_ready_i", "x_register_ready_i", "x_result_i", "x_result_valid_i", "narrow_ext_resp_i", "tcdm_ext_req_i", "dca_req_i")}),
    "blackparrot": dict(before='#include "bus.h"\nstatic Parrot parrot;', after="  parrot.ask(t);", code="  parrot.answer(t, reset);", ticks=40000, reset_every=1 << 30, fixed={"my_did_i": 0, "host_did_i": 0, "my_cord_i": 0}),
    "sha3": dict(ticks=20000, reset_every=8000, before="static bool cmd, taken; static struct { uint32_t tag; uint32_t kind; } asked;", after="""  cmd = t->io_cmd_ready; taken = t->io_mem_req_valid && t->io_mem_req_ready;
  asked = {t->io_mem_req_bits_tag, t->io_mem_req_bits_cmd};""", code="""  // the two commands of the accelerator (addresses, then length: it starts) and a memory that answers each request in order
  static int step = 0; static bool valid = false; static std::vector<std::pair<uint32_t, uint32_t>> queue;
  if (reset) { step = 0; valid = false; queue.clear(); t->io_mem_resp_valid = 0; }
  else {
    if (taken) queue.push_back({asked.tag, asked.kind});
    if (valid && cmd) { step ^= 1; valid = false; }
    if (!valid && rnd() % 4) { valid = true; t->io_cmd_bits_inst_funct = step; t->io_cmd_bits_rs1 = step ? rnd() % 600 : rnd() & 0xfffff8; t->io_cmd_bits_rs2 = rnd() & 0xfffff8; }
    t->io_mem_resp_valid = !queue.empty() && rnd() % 4;
    if (t->io_mem_resp_valid) { t->io_mem_resp_bits_tag = queue[0].first; t->io_mem_resp_bits_cmd = queue[0].second; queue.erase(queue.begin()); }
  }
  t->io_cmd_valid = valid;"""),
    "openspike": dict(ticks=20000, reset_every=8000, sample=4),
    "picorv32": dict(ticks=20000, reset_every=1000, bias={"mem_ready": 0.7, "irq": 0.01, "pcpi_wait": 0.2, "pcpi_ready": 0.3}),
    # the four large ones: Rocket and Gemmini run a program from their own ROM, so the seeds change only the reset
    "rocket64": dict(only_registers=True, no_outputs=True, ticks=300000, reset_every=1 << 30, sample=200, limit=3400),
    "gemmini": dict(only_registers=True, no_outputs=True, ticks=90000, reset_every=1 << 30, sample=25, limit=3400),
}.items():
    CHIPS[name].update(extra)

# Chips behind a bus or a cable: random numbers alone never start them, so a short random sequence does it. It runs once for each cycle of the main clock, while that clock is low.
NOC = """  // one side writes packets into a node, the other reads from another node the flits that were sent there.
  // The virtual channel changes only when all the flits were read: the reader waits for one channel at a time, so another full channel would stop both
  struct Side { int state = 0, left = 0; uint32_t data = 0; };
  static Side w, r; static int from = 0, to = 1, vc = 0, len = 0, rvc = 0, rlen = 0, sent[4][3] = {}; static bool drain = false;
  if (reset) { w = Side(); r = Side(); memset(sent, 0, sizeof sent); drain = false; }
  else {
    const int before = r.state;
    if (r.state == 1) { if (ar) r.state = 2; }
    else if (r.state == 2 && dr) r.state = 0;
    const bool empty = sent[to][0] + sent[to][1] + sent[to][2] == 0;
    if (drain && r.state == 0 && w.state == 0 && empty) { drain = false; vc = rnd() % 3; from = rnd() & 3; do to = rnd() & 3; while (to == from); }
    if (r.state == 0 && before == 0) { rvc = rnd() % 3; if (sent[to][rvc]) { rlen = rnd() % std::min(sent[to][rvc], 8); sent[to][rvc] -= rlen + 1; r.state = 1; } }
    if (w.state == 0 && drain) {}
    else if (w.state == 0) { len = rnd() % 6; w.state = 1; w.left = len; w.data = (to >> 1) << 31 | (to & 1) << 30 | len << 22 | (rnd() & 0x3fffff); }
    else if (w.state == 1) { if (aw) w.state = 2; }
    else if (w.state == 2) { if (dw) { ++sent[to][vc]; if (w.left-- == 0) w.state = 3; else w.data = rnd(); } }
    else if (bw) { w.state = 0; drain = rnd() % 2; }
  }
  t->axi_sel_out = from; t->axi_sel_in = to;
  t->noc_out_awvalid = w.state == 1; t->noc_out_awaddr = 0x1000 + 8 * vc; t->noc_out_awlen = len; t->noc_out_awsize = 2; t->noc_out_awburst = 1;
  t->noc_out_wvalid = w.state == 2; t->noc_out_wdata = w.data; t->noc_out_wstrb = 15; t->noc_out_wlast = w.left == 0; t->noc_out_bready = 1;
  t->noc_out_arvalid = 0; t->noc_in_awvalid = 0; t->noc_in_wvalid = 0; t->noc_in_bready = 1;
  t->noc_in_arvalid = r.state == 1; t->noc_in_araddr = 0x2000 + 8 * rvc; t->noc_in_arlen = rlen; t->noc_in_arsize = 2; t->noc_in_arburst = 1; t->noc_in_rready = 1;
"""

AXI = """  // two memories behind AXI: they answer only what was asked, after a random wait
  struct Memory { int reads = 0, writes = 0, data = 0; bool r = false, b = false; }; static Memory m[2];
#define SIDE(k, port, value) \\
  if (reset) m[k] = Memory(); \\
  else { m[k].reads += ask[k][0]; m[k].writes += ask[k][1]; m[k].data += ask[k][2]; if (m[k].r && ask[k][3]) { m[k].r = false; --m[k].reads; } if (m[k].b && ask[k][4]) { m[k].b = false; --m[k].writes; --m[k].data; } \\
    m[k].r |= m[k].reads > 0 && rnd() % 4; m[k].b |= m[k].writes > 0 && m[k].data > 0 && rnd() % 4; } \\
  { static uint32_t held; if (!m[k].r || ask[k][3] || !held) held = value; t->port##_rdata = held; } \\
  t->port##_rvalid = m[k].r; t->port##_rlast = 1; t->port##_rid = 0; t->port##_bid = 0; t->port##_bvalid = m[k].b;
  SIDE(0, io_axi_imem, rv32()) SIDE(1, io_axi_dmem, rnd())
"""
ASKED = """#define ASK(k, port) ask[k][0] = t->port##_arvalid && t->port##_arready; ask[k][1] = t->port##_awvalid && t->port##_awready; ask[k][2] = t->port##_wvalid && t->port##_wready; ask[k][3] = t->port##_rready; ask[k][4] = t->port##_bready;
  ASK(0, io_axi_imem) ASK(1, io_axi_dmem)"""


HASH = """  static int step = 0;
  if (reset) step = 0; else ++step;
  const int p = step %% %d; t->cs = 1; t->we = p < %d;
  if (p < %d) { t->address = 0x10 + p; t->write_data = rnd(); }
  else if (p == %d) { t->address = 0x08; t->write_data = %s; }
  else t->address = rnd() & 0xff;"""
for name, extra in {
    "sha256": dict(code=HASH % (100, 17, 16, 16, "rnd() & 0x1c | (step < 100 ? 1 : 1 + (rnd() & 1))")),
    "sha512": dict(code=HASH % (140, 33, 32, 32, "rnd() & 0x8c | (step < 140 ? 1 : 1 + (rnd() & 1))")),
    "aes": dict(code="""  static int step = 0;
  if (reset) step = 0; else ++step;
  const int p = step % 160; t->cs = 1; t->we = p < 15 || p == 80;
  t->write_data = rnd();
  if (p < 8) t->address = 0x10 + p; else if (p < 12) t->address = 0x20 + p - 8;
  else if (p == 12) t->address = 0x0a; else if (p == 13) { t->address = 0x08; t->write_data = 1; }
  else if (p == 14) t->address = 0x20; else if (p == 80) { t->address = 0x08; t->write_data = 2; }
  else t->address = rnd() & 0xff;"""),
    "i2c": dict(code="""  static int step = 0;
  if (reset) step = 0; else ++step;
  static const int reg[] = {0, 1, 2, 3, 4}; const int p = step % 300;
  t->wb_cyc_i = t->wb_stb_i = 1; t->wb_we_i = p < 10;
  t->wb_adr_i = p < 10 ? reg[p / 2] : rnd() & 7;
  if (p < 2) t->wb_dat_i = 1 + (rnd() & 1); else if (p < 4) t->wb_dat_i = 0; else if (p < 6) t->wb_dat_i = 0x80 | (rnd() & 0x40);
  else if (p < 8) t->wb_dat_i = rnd(); else if (p < 10) t->wb_dat_i = (rnd() & 1 ? 0x90 : 0x20) | (rnd() & 0x49);
  if (step % 8) { t->scl_pad_i = t->scl_padoen_o; if (step % 32) t->sda_pad_i = t->sda_padoen_o; }"""),
    "ethernet": dict(bias={"gmii_rx_er": RARE, "tx_axis_tlast": 0.01, "tx_axis_tvalid": 0.995}, fixed={"cfg_rx_enable": 1, "cfg_tx_enable": 1, "rx_clk_enable": 1, "tx_clk_enable": 1, "rx_mii_select": 0, "tx_mii_select": 0, "cfg_ifg": 12},
                     code="""  static int at = 0; static uint8_t held = 0; static bool valid = false;
  { at = (at + 1) % 100; valid = at >= 12 && at < 90; held = at < 19 ? 0x55 : at == 19 ? 0xd5 : rnd(); }
  t->gmii_rx_dv = valid; t->gmii_rxd = held; t->tx_axis_tuser = rnd() % 100 == 0;"""),
    "mor1kx": dict(bias={"iwbm_err_i": RARE, "dwbm_err_i": RARE, "iwbm_rty_i": RARE, "dwbm_rty_i": RARE, "irq_i": RARE, "du_stb_i": 0.02, "du_stall_i": RARE, "snoop_en_i": RARE, "iwbm_ack_i": 0.8}, code="  t->iwbm_dat_i = or1k();"),
    "ethmac": dict(ticks=20000, reset_every=8000, bias={"mrxerr_pad_i": RARE, "mcoll_pad_i": RARE, "m_wb_err_i": RARE, "m_wb_ack_i": 0.8}, code="""  static int step = 0, at = 0; static uint8_t nibble = 0; static bool valid = false;
  if (tick % 10 == 2) { at = (at + 1) % 400; valid = at >= 30 && at < 230; nibble = at < 45 ? 5 : at == 45 ? 0xd : rnd() & 15; }
  t->mrxdv_pad_i = valid; t->mrxd_pad_i = nibble;
  if (reset) step = 0; else ++step;
  const int p = step / 4; t->wb_cyc_i = t->wb_stb_i = step % 4 != 3; t->wb_sel_i = 15; t->wb_we_i = p < 34 || p % 500 < 10;
  static uint32_t data; if (step % 4 == 0) data = rnd(); t->wb_dat_i = data;
  if (p < 10) { static const int reg[] = {3, 4, 5, 6, 7, 8, 16, 17, 18, 19}; t->wb_adr_i = reg[p]; static const uint32_t v[] = {18, 12, 18, 0x00400600, 0x000f003f, 4}; if (p < 6) t->wb_dat_i = v[p]; }
  else if (p < 26) { const int k = p - 10; t->wb_adr_i = 0x100 + k; if (!(k & 1)) t->wb_dat_i = (k < 8 ? (64 + (data & 63)) << 16 | 0xd800 : 0xe000) | (k % 8 == 6 ? 0x2000 : 0); }
  else if (p < 27) { t->wb_adr_i = 0; t->wb_dat_i = 0x0000a423 | (data & 0x400); }
  else if (p < 30) { t->wb_adr_i = 2; t->wb_dat_i = 0x7f; }
  else if (p < 34) { static const int reg[] = {10, 12, 13, 11}; t->wb_adr_i = reg[p - 30]; if (p == 30) t->wb_dat_i = 4; if (p == 33) t->wb_dat_i = 4; }
  else if (p % 500 < 8) { t->wb_adr_i = 0x100 + (p % 8); if (!(p & 1)) t->wb_dat_i = (64 + (data & 63)) << 16 | 0xd800 | (p % 8 == 6 ? 0x2000 : 0); }
  else if (p % 500 < 10) { t->wb_adr_i = 1; t->wb_dat_i = 0x7f; }
  else { t->wb_adr_i = rnd() & 0x3ff; }"""),
    "jpeg": dict(ticks=60000, reset_every=30000, sample=4, before='#include "jpeg_data.inc"\nstatic bool taken;', after="  taken = t->inport_accept_o;", code="""  static size_t at = 0; static int image = 0; static bool waiting = false, valid = false;
  t->outport_accept_i = rnd() % 8 != 0; t->inport_strb_i = 15;
  if (reset) { at = 0; waiting = valid = false; }
  else {
    if (valid && taken && ++at >= jpeg_size[(image + seed) % 6]) { at = 0; ++image; waiting = true; }
    if (waiting && t->idle_o) waiting = false;
    valid = !waiting;
  }
  t->inport_valid_i = valid; t->inport_data_i = jpeg_data[(image + seed) % 6][at]; t->inport_last_i = at + 1 == jpeg_size[(image + seed) % 6];"""),
    "scr1": dict(ticks=12000, before="static bool ask[2][5];", after=ASKED, code=AXI),
    "cv32e40p": dict(constant={"mhpmcounter_q: only 3 of 32 counters exist with NUM_MHPMCOUNTERS = 1": 1856, "mhpmevent_q: only 1 of 32": 992}),
    "ravenoc": dict(ticks=20000, reset_every=8000,   fixed={"bypass_cdc": 0, "act_in": 1, "act_out": 1}, before="static bool aw, dw, bw, ar, dr;", after="  aw = t->noc_out_awready; dw = t->noc_out_wready; bw = t->noc_out_bvalid; ar = t->noc_in_arready; dr = t->noc_in_rvalid && t->noc_in_rlast;", code=NOC),
}.items():
    CHIPS[name].update(extra)