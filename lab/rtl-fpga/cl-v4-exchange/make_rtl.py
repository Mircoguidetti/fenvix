#!/usr/bin/env python3
"""Writes the generated files of rtl/ from the ones they come from, which belong to other folders and are never touched.

Every change is here: the text of today and the new one. Each text must be there exactly once, so a change over there that matters here stops
the program. These lists are also what has to be carried back to core-v4/ and core-v4-shell/ (docs/rtl-fpga/cl-v4-exchange/RISULTATI.md).
sources.txt lists every file of the CL, and has the sha256 of the ones of other folders, used as they are or as a starting point.

   make_rtl.py            writes rtl/ and the hashes of sources.txt
   make_rtl.py --check    rc 1 if rtl/ is not what comes out, or if a file of another folder is not the one these tests were run on"""
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
SOURCES = os.path.join(HERE, 'sources.txt')


class Between:
    """all the text from `start` (included) to `end` (excluded)"""

    def __init__(self, start, end):
        self.start, self.end = start, end


LIMITS = ('CP', 'XF', 'CN', 'NLOT', 'NAG', 'NRAC', 'NCON', 'NRIGHE', 'P')
PARAMETERS = '''  parameter int DP = 3, parameter int DT = 2,
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
  parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096
'''
PASSED = ', '.join(f'.{x}({x})' for x in ('DP', 'DT', *LIMITS))
EXCHANGE_NAMES = ('tx_v', 'tx_pronto', 'tx_a', 'tx_lotto', 'tx_corsa', 'tx_k', 'tx_riga', 'tx_ultima', 'tx_d', 'rx_v', 'rx_lotto', 'rx_corsa',
                  'rx_k', 'rx_riga', 'rx_ultima', 'rx_d', 'cr_v', 'cr_pronto', 'cr_a', 'cr_lotto', 'cred_v', 'cred_lotto')
WIRES = ',\n    '.join(', '.join(f'.{x}({x})' for x in EXCHANGE_NAMES[i:i + 8]) for i in range(0, len(EXCHANGE_NAMES), 8))

BRIDGE = [
    ('// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv: non si cambia a mano. La risposta della macchina arriva dopo, e le letture si chiedono in fila.\n',
     '// Written by cl-v4-exchange/make_rtl.py from core-v4-shell/rtl/fnx4_cl.sv: do not change it by hand. New: the ports of the exchange,\n'
     '// the sizes as parameters, register 0x30 (reset of the cores only) and bit 4 of 0x08.\n'
     '// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv. La risposta della macchina arriva dopo, e le letture si chiedono in fila.\n'),
    ('  parameter int NPREP = 4\n) (\n', '  parameter int NPREP = 4,\n' + PARAMETERS + ') (\n'),
    ('  input  logic          pcis_rready,\n', '''  input  logic          pcis_rready,
  // lots and credits between the machine and the exchange (SCAMBIO.md §4)
  output logic          tx_v, input logic tx_pronto,
  output logic [7:0]    tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]    tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic          rx_v,
  input  logic [15:0]   rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]    rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic          cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic          cred_v, input logic [15:0] cred_lotto,
'''),
    ("                          OCL_IND_RLO = 32'h20, OCL_IND_RHI = 32'h24, OCL_MACCH = 32'h40;\n",
     "                          OCL_IND_RLO = 32'h20, OCL_IND_RHI = 32'h24, OCL_RST_CORE = 32'h30, OCL_MACCH = 32'h40;\n"),
    ('  wire rst = !rst_n;\n', '''  wire rst = !rst_n;
  // reset of the machine and its cores only (register 0x30, bit 0): bridge and exchange go on. A level: the host writes 1, reads it back,
  // writes 0, reads it back. Only with the exchange off and `stopped` (SCAMBIO.md §4, rule 7): nothing here checks it
  logic rst_core;
'''),
    ('  fnx_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK), .NPREP(NPREP)) u_m (\n    .clk(clk), .rst(rst), ',
     '  fnx_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK), .NPREP(NPREP),\n                 ' + PASSED + ') u_m (\n'
     '    ' + WIRES + ',\n    .clk(clk), .rst(rst || rst_core), '),
    ("  logic [3:0]  err;                            // 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst\n  logic [3:0]  err_set;\n",
     "  logic [4:0]  err;                            // 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst, 4 request lost in the reset of the cores\n"
     "  logic [4:0]  err_set;\n"),
    ('  logic [3:0]  err_spegni;\n', '''  logic [4:0]  err_spegni;
  // bit 4: a write, or a read of a core, that the reset of the cores can throw away. In the machine it goes through RIT registers, so the
  // ones of the last RIT cycles count too, like a PCIS write not finished yet
  wire         h_tocca = h_req && (h_we || !h_addr[31]);
  logic [RIT:1] h_in_viaggio;
  logic        rst_core_va;                    // this cycle the OCL writes 1 in 0x30
  always_ff @(posedge clk) h_in_viaggio <= rst ? '0 : {h_in_viaggio[RIT-1:1], h_tocca};
'''),
    ("err_spegni = w_d[3:0];\n", '''err_spegni = w_d[4:0];
    rst_core_va = os == O_LIBERO && aw_ok && w_ok && aw_a == OCL_RST_CORE && w_d[0];
    if (rst_core && h_tocca) err_set[4] = 1'b1;
    if (rst_core_va && (h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)) err_set[4] = 1'b1;
'''),
    ("      os <= O_LIBERO; aw_ok <= 1'b0; w_ok <= 1'b0; ar_ok <= 1'b0;\n",
     "      os <= O_LIBERO; aw_ok <= 1'b0; w_ok <= 1'b0; ar_ok <= 1'b0; rst_core <= 1'b0;\n"),
    ('              OCL_IND_WHI: ind_whi <= w_d;\n', '              OCL_IND_WHI: ind_whi <= w_d;\n              OCL_RST_CORE: rst_core <= w_d[0];\n'),
    ("              OCL_ERRORI: o_rdata <= {28'b0, err};\n", "              OCL_ERRORI: o_rdata <= {27'b0, err};\n"),
    ('              OCL_IND_RHI: o_rdata <= ind_rhi;\n', "              OCL_IND_RHI: o_rdata <= ind_rhi;\n              OCL_RST_CORE: o_rdata <= {31'b0, rst_core};\n"),
]

TOP = [
    ("// template non è cambiato. Non si cambia a mano: si rifà con fai_top.py.\n",
     '// template non è cambiato.\n// Then cl-v4-exchange/make_rtl.py, from fase3/f2/fnx_cl_f2.sv: do not change it by hand. The PCIM section (all zeros) gives way to\n'
     '// exchange_shell, the OCL goes through it, and the sizes of the v4 machine are parameters.\n'),
    ('      parameter logic [2047:0] MEM_MASK = \'1\n    )\n', "      parameter logic [2047:0] MEM_MASK = '1,\n    " + PARAMETERS.replace('\n  ', '\n      ').rstrip(' ') + '    )\n'),
    (Between('//=============================================================================\n// PCIM\n', '//=============================================================================\n// PCIS e OCL'), ''),
    ('  fnx_cl #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK)) u_fnx (\n', '''//=============================================================================
// PCIM, and the OCL on its way to the CL: the exchange. Its reset is the shell's: register 0x30 resets the cores, not the exchange
//=============================================================================
  logic [31:0]  ocl_awaddr, ocl_wdata, ocl_araddr, ocl_rdata;
  logic [3:0]   ocl_wstrb;                     // not used by the bridge: it writes whole words
  logic [1:0]   ocl_bresp, ocl_rresp;
  logic         ocl_awvalid, ocl_awready, ocl_wvalid, ocl_wready, ocl_bvalid, ocl_bready, ocl_arvalid, ocl_arready, ocl_rvalid, ocl_rready;
  logic         tx_v, tx_pronto, tx_ultima, rx_v, rx_ultima, cr_v, cr_pronto, cred_v;
  logic [7:0]   tx_a, tx_riga, rx_riga, cr_a;
  logic [15:0]  tx_lotto, tx_corsa, rx_lotto, rx_corsa, cr_lotto, cred_lotto;
  logic [31:0]  tx_k, rx_k;
  logic [511:0] tx_d, rx_d;
  exchange_shell u_exchange (.clk(clk_main_a0), .rst_n(rst_n_qq), .rx_pronto(1'b1), .*);

  fnx_cl #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK),
           ''' + PASSED + ''') u_fnx (
    ''' + WIRES + ',\n'),
    (Between('    .ocl_awaddr(ocl_cl_awaddr)', '    .pcis_awid('), '''    .ocl_awaddr(ocl_awaddr), .ocl_awvalid(ocl_awvalid), .ocl_awready(ocl_awready),
    .ocl_wdata(ocl_wdata), .ocl_wvalid(ocl_wvalid), .ocl_wready(ocl_wready),
    .ocl_bresp(ocl_bresp), .ocl_bvalid(ocl_bvalid), .ocl_bready(ocl_bready),
    .ocl_araddr(ocl_araddr), .ocl_arvalid(ocl_arvalid), .ocl_arready(ocl_arready),
    .ocl_rdata(ocl_rdata), .ocl_rresp(ocl_rresp), .ocl_rvalid(ocl_rvalid), .ocl_rready(ocl_rready),
'''),
]

CORE = [
    ('module fnx4_core #(\n', '// Written by cl-v4-exchange/make_rtl.py from core-v4/rtl/fnx4_core.sv: do not change it by hand. New: program and local memory go in the URAMs,\n'
     '// one each with W = 16,384 and P = 4,096. Timing and behaviour are the same.\nmodule fnx4_core #(\n'),
    ('  logic [63:0] im [0:P-1];\n', '  (* ram_style = "ultra" *) logic [63:0] im [0:P-1];\n'),
    ('  logic [15:0] mem [0:W-1] /*verilator public_flat_rw*/;\n', '''  // local memory: rows of 4 words, the shape of a URAM. Word a is quarter a[1:0] of row a / 4; a write changes one quarter
  localparam int RIGHE = (W + 3) / 4;
  localparam int RB = (RIGHE > 1) ? $clog2(RIGHE) : 1;
  (* ram_style = "ultra" *) logic [63:0] mem [0:RIGHE-1] /*verilator public_flat_rw*/;
'''),
    ('''        if (m_we && m_wa < 16'(W)) mem[m_wa[WB-1:0]] <= m_wd;
        mem_q <= (m_ra < 16'(W)) ? mem[m_ra[WB-1:0]] : 16'd0;
      end
''', '''        for (int q = 0; q < 4; q++) if (m_we && m_wa < 16'(W) && m_wa[1:0] == 2'(q)) mem[m_wa[2 +: RB]][16*q +: 16] <= m_wd;
        mem_riga <= mem[m_ra[2 +: RB]];
        mem_quarto <= m_ra[1:0];
        mem_oltre <= m_ra >= 16'(W);
      end
      // the word is chosen after the memory. LLD and LST in flight on the same word are forbidden (ISA 2.4), on the same row they are not:
      // the quarters that are not being written come out right whichever port the URAM serves first
      assign mem_q = mem_oltre ? 16'd0 : mem_riga[16*mem_quarto +: 16];
'''),
    ('    if (MEM) begin : g_mem\n', '    if (MEM) begin : g_mem\n      logic [63:0] mem_riga;\n      logic [1:0]  mem_quarto;\n      logic        mem_oltre;\n'),
    ("  localparam int WB = (W > 1) ? $clog2(W) : 1;\n", ''),
]

# file of rtl/ -> (where it comes from, changes)
GENERATED = {
    'fnx4_core.sv': ('core-v4/rtl/fnx4_core.sv', CORE),
    'fnx4_cl.sv': ('core-v4-shell/rtl/fnx4_cl.sv', BRIDGE),
    'fnx_cl_f2.sv': ('fase3/f2/fnx_cl_f2.sv', TOP),
}


def change(text, changes, name):
    for old, new in changes:
        if isinstance(old, Between):
            if text.count(old.start) != 1:
                raise SystemExit(f'{name}: this text is there {text.count(old.start)} times, not once:\n{old.start}')
            i = text.index(old.start)
            old = text[i:text.index(old.end, i)]
        if text.count(old) != 1:
            raise SystemExit(f'{name}: this text is there {text.count(old)} times, not once:\n{old}')
        text = text.replace(old, new)
    return text


def generate(name):
    path, changes = GENERATED[name]
    return change(open(os.path.join(LAB, path), encoding='utf-8').read(), changes, path)


def sources():
    """[(path from lab/rtl-fpga, sha256 or None, is it a file of the CL)], in the order of sources.txt"""
    out = []
    for line in open(SOURCES, encoding='utf-8'):
        if line.strip() and line[0] != '#':
            kind, path, *sha = line.split()
            out.append((path, sha[0] if sha else None, kind == 'cl'))
    return out


def cl_files(rtl=os.path.join(HERE, 'rtl')):
    """the files of the CL in order, with full paths; `rtl`: another folder with the files of ours, for the faults"""
    return [os.path.join(rtl, os.path.basename(p)) if p.startswith('cl-v4-exchange/') else os.path.join(LAB, p) for p, _s, cl in sources() if cl]


def sha(path):
    return hashlib.sha256(open(os.path.join(LAB, path), 'rb').read()).hexdigest()


def check():
    """the list of what is not as it should be"""
    bad = [f'rtl/{n} is not what make_rtl.py writes' for n in GENERATED if open(os.path.join(HERE, 'rtl', n), encoding='utf-8').read() != generate(n)]
    listed = [p for p, _s, _c in sources()]
    bad += [f'{p} is not in sources.txt' for p, _c in GENERATED.values() if p not in listed]
    return bad + [f'{p} has changed since these tests' for p, s, _c in sources() if not p.startswith('cl-v4-exchange/') and sha(p) != s]


if __name__ == '__main__':
    if sys.argv[1:] == ['--check']:
        wrong = check()
        print('\n'.join(wrong) or 'rtl/ and sources.txt: as they should be')
        sys.exit(bool(wrong))
    for n in GENERATED:
        with open(os.path.join(HERE, 'rtl', n), 'w', encoding='utf-8') as f:
            f.write(generate(n))
    lines = open(SOURCES, encoding='utf-8').read().splitlines()
    with open(SOURCES, 'w', encoding='utf-8') as f:
        for line in lines:
            if line.strip() and line[0] != '#' and not line.split()[1].startswith('cl-v4-exchange/'):
                line = ' '.join([*line.split()[:2], sha(line.split()[1])])
            f.write(line + '\n')
