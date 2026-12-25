#!/usr/bin/env python3
"""Measures the public designs that should be large, with the same rule as the 25 (cells.py). Usage: python3 large.py [NAME ...]; writes results/large.tsv
python3 large.py fetch [NAME ...] downloads them first, at the commits of COMMITS.
Each design: address, commit, top, then roots (folders whose .v and .sv are read), or list (a script that prints the files), first (files read before the
others), skip (names left out: other targets, test benches, second copies of memories), include, define, and prepare (commands run inside the repository)."""
import concurrent.futures
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cells  # noqa: E402

ROOT = os.environ.get("CHIPS", "/home/claude/chips"); BIG = ROOT + "/big"
WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work") + "/large"
BENDER = os.environ.get("BENDER", ROOT + "/tools/bender/bender")
VEER = "RV_ROOT=$PWD perl configs/{0}.config -target=default -snapshot=campaign"

# tc_sram of the PULP designs: an asynchronous reset over the whole array makes every bit of it a flip-flop, and gigabytes of them. Without it the array stays a memory, as cells.py wants: its bits are counted as memory bits, no longer as logic cells
MEMORIES = [("    // write memory array without initialization\n    always_ff @(posedge clk_i or negedge rst_ni)", "    always_ff @(posedge clk_i)"),
            ("    // write memory array\n    always_ff @(posedge clk_i or negedge rst_ni)", "    always_ff @(posedge clk_i)"), ("        sram <= init_val;\n", ""),
            # its contents at the start are for simulation, and Yosys needs hours to run the loop (slang skips it: MemPool writes it in another way and does not need this)
            ("for (int unsigned i = 0; i < NumWords; i++) begin\n      case (SimInit)", "for (int unsigned i = 0; i < 1; i++) begin\n      case (SimInit)")]

LARGE = {
    "openc910": dict(url="https://github.com/XUANTIE-RV/openc910", folder="openc910", top="openC910", head=["C910_RTL_FACTORY/gen_rtl/cpu/rtl/cpu_cfig.h", "C910_RTL_FACTORY/gen_rtl/mmu/rtl/sysmap.h"], roots=["C910_RTL_FACTORY/gen_rtl"]),
    "openc906": dict(url="https://github.com/XUANTIE-RV/openc906", folder="openc906", top="openC906", head=["C906_RTL_FACTORY/gen_rtl/" + x for x in ("cpu/rtl/cpu_cfig.h", "dtu/rtl/aq_dtu_cfig.h", "idu/rtl/aq_idu_cfig.h", "lsu/rtl/aq_lsu_cfig.h", "mmu/rtl/sysmap.h", "tdt/rtl/top/tdt_define.h", "tdt/rtl/top/tdt_dmi_define.h")], roots=["C906_RTL_FACTORY/gen_rtl"]),
    "opene902": dict(url="https://github.com/XUANTIE-RV/opene902", folder="opene902", top="openE902", head=["E902_RTL_FACTORY/gen_rtl/cpu/rtl/cpu_cfig.h"], roots=["E902_RTL_FACTORY/gen_rtl"]),
    "nyuzi": dict(url="https://github.com/jbush001/NyuziProcessor", folder="NyuziProcessor", top="nyuzi_top", define=["TOP_NYUZI"], first=[HERE + "/large_tops.sv"], roots=["hardware/core"], include=["hardware/core"]),
    "veer-eh1": dict(url="https://github.com/chipsalliance/Cores-VeeR-EH1", folder="Cores-VeeR-EH1", top="veer_wrapper", roots=["design"], prepare=VEER.format("veer"),
                     include=["design/include", "design/lib", "design/dmi", "snapshots/campaign"], head=["snapshots/campaign/common_defines.vh"]),
    "veer-eh2": dict(url="https://github.com/chipsalliance/Cores-VeeR-EH2", folder="Cores-VeeR-EH2", top="eh2_veer_wrapper", slang="", limit=14000, define=["VERILATOR"], roots=["design"], prepare=VEER.format("veer"),
                     include=["design/include", "design/lib", "design/dmi", "snapshots/campaign"], head=["snapshots/campaign/common_defines.vh", "snapshots/campaign/eh2_pdef.vh"]),
    # its own config/2_lanes.mk: with 4 lanes Yosys needs more than 14 GB
    "ara": dict(url="https://github.com/pulp-platform/ara", folder="ara", top="ara_soc", limit=14000, slang="-G NrLanes=2 -G VLEN=2048 -G L2NumWords=1024", patch=[("typedef logic [LOG2_MAX_SEW_BYTE:0] max_sew_byte_t;", ""), ("max_sew_byte_t'(", "4'("), ("$error(\"Error. Supported", "; //"), ("csr_vtype_q.vsew.next()", "vew_e'(csr_vtype_q.vsew + 1)"), ("csr_vtype_q.vsew.prev()", "vew_e'(csr_vtype_q.vsew - 1)"), ("ara_req.emul.next()", "vlmul_e'(ara_req.emul + 1)"), *MEMORIES], prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t cv64a6_imafdcv_sv39 "
                "-t tech_cells_generic_include_tc_sram -t tech_cells_generic_include_tc_clk -t exclude_first_pass_decoder -t synthesis -t verilator -t tech_cells_generic_exclude_deprecated "
                "--define NR_LANES=2 --define VLEN=2048 --define ARIANE_ACCELERATOR_PORT=1 --define COMMON_CELLS_ASSERTS_OFF"),
    "redmule": dict(url="https://github.com/pulp-platform/redmule", folder="redmule", top="redmule_mm_wrap", limit=14000, slang="", skip=r"common_cells.*/mem_to_banks\.sv",      # its AXI blocks bring their own, and nothing else uses this one. Not read yet: its memory port needs a top of ours that gives the sizes
                    prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t synthesis --define COMMON_CELLS_ASSERTS_OFF"),
    "pulpissimo": dict(url="https://github.com/pulp-platform/pulpissimo", folder="pulpissimo", top="pulpissimo", define=["TOP_PULPISSIMO"], first=[HERE + "/large_tops.sv", "hw/vendored_ips/gpio/src/gpio_input_stage_no_clk_gates.sv"], patch=MEMORIES, prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t rtl_sim -t synthesis --define COMMON_CELLS_ASSERTS_OFF"),
    "cva6": dict(url="https://github.com/openhwgroup/cva6", folder="cva6", submodules=["core/cache_subsystem/hpdcache", "core/cvfpu"], top="cva6", slang="", patch=[("CVA6Cfg = config_pkg::cva6_cfg_empty,\n\n    // RVFI PROBES", "CVA6Cfg = build_config_pkg::build_config(cva6_config_pkg::cva6_cfg),\n"),
                 ("rvfi_probes_t = logic,", "rvfi_probes_t = struct packed { `RVFI_PROBES_CSR_T(CVA6Cfg) csr; `RVFI_PROBES_INSTR_T(CVA6Cfg) instr; },"), *((f"assign {x}bufferable", "//") for x in ("mem_req_read_idext_arb.mem_req_", "dcache_write_idx.mem_req_", "hpdcache_req.pma.", "hpdcache_req_pma_o.", "hpicache_req_pma_o.")), *((f"bufferable: {x}", "//") for x in ("ypb_amo_req_i", "ypb_store_req_i", "1'b0,")),      # the cache of this commit does not have that bit
                 ("noc_req_t  = logic", "noc_req_t  = ariane_axi::req_t"), ("noc_resp_t = logic", "noc_resp_t = ariane_axi::resp_t")], first=["corev_apu/tb/ariane_axi_pkg.sv"], include=["core/cache_subsystem/hpdcache/rtl/include"], prepare="git submodule update -q --init --recursive --depth 1 core/cvfpu core/cache_subsystem/hpdcache",
                 list="sed 's/${TARGET_CFG}/profile_perf64_axi/;s#${HPDCACHE_DIR}#${CVA6_REPO_DIR}/core/cache_subsystem/hpdcache#' core/cache_subsystem/hpdcache/rtl/hpdcache.Flist core/Flist.cva6"),
    "caliptra": dict(url="https://github.com/chipsalliance/caliptra-rtl", folder="caliptra-rtl", submodules=["submodules/adams-bridge"], top="caliptra_top", limit=14000, slang="", patch=[("    output logic                       jtag_tdoEn,  // JTAG TDO enable\n\n    //SoC AXI Interface\n    axi_if.w_sub s_axi_w_if,\n    axi_if.r_sub s_axi_r_if,", "    output logic                       jtag_tdoEn,  // JTAG TDO enable\n\n"), ("    // AXI Manager INF\n    axi_if.w_mgr m_axi_w_if,\n    axi_if.r_mgr m_axi_r_if,\n\n    // Caliptra Memory Export Interface\n    el2_mem_if.veer_sram_src           el2_mem_export,\n    abr_mem_if.req                     abr_memory_export,", ""),
                     ("    logic        [2:0]          s_axi_active    ;", "    logic        [2:0]          s_axi_active    ;\n    axi_if #(.AW(`CALIPTRA_SLAVE_ADDR_WIDTH(`CALIPTRA_SLAVE_SEL_SOC_IFC)), .DW(`CALIPTRA_AXI_DATA_WIDTH), "
                      ".IW(`CALIPTRA_AXI_ID_WIDTH), .UW(`CALIPTRA_AXI_USER_WIDTH)) s_axi_w_if(.clk, .rst_n(cptra_rst_b)), s_axi_r_if(.clk, .rst_n(cptra_rst_b));\n    axi_if #(.AW(`CALIPTRA_AXI_DMA_ADDR_WIDTH), .DW(CPTRA_AXI_DMA_DATA_WIDTH), "
                      ".IW(CPTRA_AXI_DMA_ID_WIDTH), .UW(CPTRA_AXI_DMA_USER_WIDTH)) m_axi_w_if(.clk, .rst_n(cptra_rst_b)), m_axi_r_if(.clk, .rst_n(cptra_rst_b));\n    el2_mem_if el2_mem_export(); abr_mem_if abr_memory_export();"),
                     # slang wants the reset of a flip-flop as a plain name: these become synchronous, the number of registers does not change
                     *((f"@(posedge clk or negedge hwif_in.{x})", "@(posedge clk)") for x in ("core_only_rst_b", "cptra_pwrgood", "cptra_rst_b", "error_reset_b", "hard_reset_b", "reset_b")),
                     *((f"foreach(soc_ifc_reg_hwif_in.{x}[i])", f"for (int i = 0; i < $size(soc_ifc_reg_hwif_in.{x}); i++)") for x in ("fuse_manuf_dbg_unlock_token", "fuse_hek_seed")),
                     *((f"foreach ({x}.data_out[idx])", f"for (int idx = 0; idx < $size({x}.data_out); idx++)") for x in ("hw2reg", "reg2hw"))], prepare="git submodule update -q --init --depth 1 submodules/adams-bridge", list="sed \"s#\\${CALIPTRA_ROOT}#$PWD#;s#\\${CALIPTRA_PRIM_ROOT}#$PWD/src/caliptra_prim_generic#;s#\\${CALIPTRA_PRIM_MODULE_PREFIX}#caliptra_prim_generic#\" src/integration/config/caliptra_top.vf"),
    # the options of its own config/minpool.mk and config/config.mk: 16 cores (the full MemPool has 256, too many for our machine)
    "mempool": dict(url="https://github.com/pulp-platform/mempool", folder="mempool", top="mempool_system", limit=14000, slang="",
                    # links between sub-groups: with one sub-group per group there are none, and slang refuses the empty range [0:1]
                    patch=[(f"  assign {x}[NumSubGroupsPerGroup-1:1]", "  // ") for x in ("tcdm_sg_master_resp", "tcdm_sg_master_resp_valid", "tcdm_sg_master_resp_ready_o", "tcdm_sg_slave_req", "tcdm_sg_slave_req_valid", "tcdm_sg_slave_req_ready_o")] + MEMORIES + [
                        # a loop whose steps come from a register has no fixed length for a synthesis tool: the same bits when no sum goes over 32 bits, one step for each core
                        ("for (int i = ctrl_reg2hw.wake_up_offst.q; i < NumCores; i = i + ctrl_reg2hw.wake_up_strd.q) begin\n        wake_up_mask_d[i] = 1'b1;",
                         "for (int i = 0; i < NumCores; i++) begin\n        if (ctrl_reg2hw.wake_up_offst.q + i * ctrl_reg2hw.wake_up_strd.q < NumCores) wake_up_mask_d[ctrl_reg2hw.wake_up_offst.q + i * ctrl_reg2hw.wake_up_strd.q] = 1'b1;")],
                    prepare="BENDER checkout", list="BENDER script flist-plus -t rtl -t synthesis "
                    "--define COMMON_CELLS_ASSERTS_OFF", define="minpool NUM_CORES=16 NUM_CORES_PER_TILE=4 NUM_DIVSQRT_PER_TILE=1 NUM_GROUPS=4 BANKING_FACTOR=4 L2_BASE=32'd2147483648 L2_SIZE=32'd4194304 L2_BANKS=4 L1_BANK_SIZE=1024 "
                    "BOOT_ADDR=32'd2684354560 XPULPIMG=1 ZFINX=1 ZQUARTERINX=0 XDIVSQRT=1 SNITCH_TRACE=0 NUM_REDMULE_TILES=0 USE_BURST=0 AXI_DATA_WIDTH=256 RO_LINE_WIDTH=256 DMAS_PER_GROUP=1 AXI_HIER_RADIX=2 AXI_MASTERS_PER_GROUP=1 "
                    "SEQ_MEM_SIZE=512 XQUEUE_SIZE=0 NUM_SUB_GROUPS_PER_GROUP=1 REMOTE_GROUP_LATENCY_CYCLES=7".split()),
    "verigpu": dict(url="https://github.com/hughperkins/VeriGPU", folder="VeriGPU", top="gpu_die", slang="", patch=[("[adder_width - 1:0]", "[31:0]"), ("[width - 1:0]", "[31:0]"), ("`assert_known(rst);\n        if(~rst)", "if(~rst)"), ("reg [pos_width - 1:0]", "reg [$clog2(float_mant_width * 2) - 1:0]")], roots=["src"], first=["src/generated/mul_pipeline_cycle_24bit_2bpc.sv", "src/generated/mul_pipeline_cycle_32bit_2bpc.sv", "src/mem_small.sv", "src/assert_ignore.sv", "src/float/float_params.sv", "src/op_const.sv", "src/const.sv", "src/int/chunked_add_task.sv", "src/int/chunked_sub_task.sv"], skip="test"),
    "h265-encoder": dict(url="https://github.com/openasic-org/h265-encoder-rtl", folder="h265-encoder-rtl", top="h265enc_top", roots=["rtl", "lib"]),
}


COMMITS = {
    "openc910": "b91c90914c19f114d35c8f6b73408eb241ed847c",
    "openc906": "b0c06eb1f8b3bae663bd8b87eac89ff48e68a57f",
    "opene902": "991836411b405ac6a0a8d7668f2f5de6fa2a5b8c",
    "nyuzi": "55b7220ab456e75359ac0184128920410b11ed3e",
    "veer-eh1": "d04b1c7ae675a63dc4307cacfd10547ec937b928",
    "veer-eh2": "32bdfe24c0194a5b625a70624144e4c6dec5f682",
    "ara": "56f1008049d98915a39aa068c1d3d0b6d9d25668",
    "redmule": "bda4b9fa3a0ef9ec84dee7cc4c3078dcd40460ef",
    "pulpissimo": "bfc3d9a1ef72443464509a22d948f0a6f5b65b4c",
    "cva6": "bc70d82da186048a64b95060fb22f388895a2909",
    "caliptra": "078c5f06133cc31f4c5b192b1dc215796ee4781b",
    "mempool": "dd93f4641269637de1b877423e41ff713fbc6804",
    "verigpu": "301c7cec9d5598d9c6854fac2314d7009f714760",
    "h265-encoder": "832e564a8e59dd90a18fb7ee8e2ed87d96aa03bc",
}


def sources(c, repo):
    """files, folders of includes and macros"""
    include = [os.path.join(repo, x) for x in c.get("include", [])]; define = list(c.get("define", []))
    first = [os.path.join(repo, x) for x in c.get("head", []) + c.get("first", [])]; skip = re.compile(c.get("skip", r"(?!)")); found, seen, folders = [], set(), set()
    if "list" in c:
        text = subprocess.run(c["list"].replace("BENDER", BENDER), shell=True, cwd=repo, capture_output=True, text=True, check=True).stdout
        for x in text.split("\n"):
            x = x.split("//")[0].strip().replace("${CVA6_REPO_DIR}", repo)
            if x.startswith("+incdir+"): include.append(x[8:])
            elif x.startswith("+define+"): define.append(x[8:])
            elif x.endswith((".v", ".sv", ".svh")) and not skip.search(x): found.append(os.path.join(repo, x))
        files = list(dict.fromkeys([*first, *found]))
    else:
        for r in c["roots"]:
            for place, _, names in sorted(os.walk(os.path.join(repo, r))):
                if any(n.endswith((".vh", ".svh", ".h", ".v", ".sv")) for n in names): folders.add(place)
                found += [os.path.join(place, n) for n in sorted(names) if n.endswith((".v", ".sv")) and not skip.search(os.path.join(place, n))]
        rows = []
        for p in found:
            if p in first: continue
            with open(p, errors="replace") as f: text = f.read()
            here = set(re.findall(r"^\s*(?:module|package|interface)\s+(?:automatic\s+|static\s+)?(\w+)", text, re.M))
            if not here or here & seen: continue
            seen |= here; rows.append((0 if re.search(r"^\s*package\s", text, re.M) else 1, p))
        files = [*first, *(p for _, p in sorted(rows, key=lambda x: x[0]))] if not first or not first[0].startswith(HERE) else [*(p for _, p in sorted(rows, key=lambda x: x[0])), *first]
    return files, list(dict.fromkeys([*include, *sorted(folders)])), define


def measure(name):
    c = LARGE[name]; repo = os.path.join(BIG, c["folder"]); d = f"{WORK}/{name}"; limit = int(os.environ.get("LIMIT", c.get("limit", 3000)))
    subprocess.run(["rm", "-rf", d]); os.makedirs(d)      # or the reason of an old run could end up in the row
    commit = subprocess.run(["git", "-C", repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip(); files = []
    try:
        if "prepare" in c:
            r = subprocess.run(c["prepare"].replace("BENDER", BENDER), shell=True, cwd=repo, capture_output=True, text=True)
            if r.returncode: raise cells.Failed("prepare: " + (r.stderr or r.stdout)[-200:])
        files, folders, define = sources(c, repo)
        slang = "slang" in c
        if "head" not in c and not (slang and "list" in c):      # the files named first stay even when they only define macros
            always = [os.path.join(repo, x) for x in c.get("first", []) if not x.startswith("/")]; files = [*always, *(x for x in cells.reached(files, c["top"]) if x not in always)]
        names = ["-DSYNTHESIS", *("-D" + x for x in define)]; include = ["-I" + x for x in folders]; how = "yosys"
        if slang:
            how = "slang, then yosys"; read = cells.slang(files, names, include, c["top"], d, c)
        elif any(x.endswith(".sv") for x in files):
            how = "sv2v, then yosys"; cells.convert(files, names, include, d, limit, c)
            read = f"read_verilog -sv -defer {d}/all.v; "
        elif "head" in c:      # Yosys forgets the macros at the end of each file: one file, with the headers first
            with open(d + "/all.v", "w") as f:
                for p in files:
                    with open(p, errors="replace") as g: f.write(g.read() + "\n")
            read = f"read_verilog -sv -defer {' '.join([*names, *include])} {d}/all.v; "
        else: read = f"read_verilog -sv -defer {' '.join([*names, *include, *files])}; "
        row = cells.measure(read, c["top"], d, limit)
        return [name, c["url"], commit, c["top"], row[1], row[0], row[2], row[3], f"{len(files)} files, {how}", ""]
    except (cells.Failed, OSError, subprocess.SubprocessError) as e:
        return [name, c["url"], commit, c["top"], "not measured", "", "", "", f"{len(files)} files", (str(e) + " " + cells.reason(d + "/logic.log"))[:260].replace("\t", " ").replace("\n", " ").replace(BIG, "").replace(WORK, "")]


def fetch(names):
    for n in names:
        repo = os.path.join(BIG, LARGE[n]["folder"]); git = ["git", "-C", repo]; subprocess.run(["git", "init", "-q", repo], check=True)
        subprocess.run([*git, "fetch", "-q", "--depth", "1", LARGE[n]["url"], COMMITS[n]], check=True); subprocess.run([*git, "-c", "advice.detachedHead=false", "checkout", "-q", COMMITS[n]], check=True)
        if LARGE[n].get("submodules"): subprocess.run([*git, "submodule", "update", "-q", "--init", "--depth", "1", *LARGE[n]["submodules"]], check=True)
        print(n, COMMITS[n], flush=True)


def main():
    if sys.argv[1:2] == ["fetch"]: return fetch(sys.argv[2:] or list(LARGE))
    names = sys.argv[1:] or list(LARGE); path = HERE + "/results/large.tsv"; os.makedirs(HERE + "/results", exist_ok=True); rows = {}
    at = {n: subprocess.run(["git", "-C", os.path.join(BIG, LARGE[n]["folder"]), "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip() for n in names if os.path.isdir(os.path.join(BIG, LARGE[n]["folder"], ".git"))}
    missing = [n for n in names if at.get(n) != COMMITS[n]]
    if missing: raise SystemExit("not downloaded, or not at its commit: " + " ".join(missing) + " (large.py fetch NAME ...)")      # or good rows would become "not measured"
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "1"))) as pool:
        for row in pool.map(measure, names): rows[row[0]] = list(map(str, row)); print("\t".join(rows[row[0]]), flush=True)
    if os.path.exists(path):
        with open(path) as f:
            for l in f.read().split("\n")[1:]:
                x = l.split("\t")
                if l and rows.get(x[0], x)[4] == "not measured" and x[4] != "not measured": print("kept the old measure:", x[0]); rows[x[0]] = x      # a failure never deletes a number
                if l: rows.setdefault(x[0], x)
    with open(path, "w") as f: f.write("name\tproject\tcommit\ttop\tgroup\tcells\tlogic_cells\tmemory_bits\tfiles\terror\n" + "".join("\t".join(rows[n]) + "\n" for n in LARGE if n in rows))


if __name__ == "__main__": main()
