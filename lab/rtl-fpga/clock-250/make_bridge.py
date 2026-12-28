#!/usr/bin/env python3
"""clock-250/rtl/fnx4_cl.sv: the bridge of today (core-v4-shell/rtl/fnx4_cl.sv) with shorter paths. Every signal keeps its cycle: only where the checks are done changes.

What the 24/12 synthesis found slow is the write of a beat: byte enables of the lane -> does this lane go to the port -> `pcis_wready` -> 512 registers. Here the checks of the
eight lanes are done when the beat comes in, those of the address one beat before, and of the OCL address when it comes in. At the graft these changes go into fai_ponte.py.

   make_bridge.py            writes rtl/fnx4_cl.sv
   make_bridge.py --check    rc 1 if the one in the repository is not this one
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TODAY, MINE = os.path.join(HERE, '..', 'core-v4-shell', 'rtl', 'fnx4_cl.sv'), os.path.join(HERE, 'rtl', 'fnx4_cl.sv')

CHANGES = [                                                          # (text of today, new text, how many times it is there)
    ('// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv: non si cambia a mano.', '// Fatto da clock-250/make_bridge.py da core-v4-shell/rtl/fnx4_cl.sv: non si cambia a mano.', 1),
    ("  logic [63:0]  p_strb;\n",
     "  // i conti sulla battuta si fanno quando entra, quelli sull'indirizzo durante la battuta prima: qui si leggono solo registri\n"
     "  logic [7:0]   p_piena, p_vuota;              // corsie con tutti i byte, e con nessuno: la [0] è quella in corso\n"
     "  logic         p_fuori;                       // la battuta è sopra i 32 GiB della finestra\n"
     "  logic         p_dentro;                      // !p_fuori && !p_cattivo\n"
     "  logic [57:0]  p_riga_dopo;                   // p_riga + 1, buona dal ciclo dopo\n"
     "  logic         p_fuori_dopo;                  // buona dal ciclo dopo ancora: una battuta ne dura almeno 8\n"
     "  logic         p_finisce;                     // scrittura, corsia 7, non è l'ultima battuta\n", 1),
    ("  wire [7:0]  strb_c = p_strb[p_corsia*8 +: 8];\n", "", 1),
    ("  wire        fuori_c = parola_c[60:32] != 0;  // sopra i 32 GiB della finestra\n", "", 1),
    ("  wire [60:0] parola_c = {p_riga, p_corsia};   // indirizzo / 8 della corsia\n", "  wire [31:0] parola_c = {p_riga[28:0], p_corsia};     // indirizzo / 8 della corsia\n", 1),
    ("  wire        w_ultima_corsia = ps == P_WCORSIE && p_corsia == 3'd7;\n", "", 1),
    ("  wire        w_corsia_va = !(p_cattivo || fuori_c || strb_c != 8'hFF);   // questa corsia va alla porta\n",
     "  wire        w_corsia_va = p_dentro && p_piena[0];      // questa corsia va alla porta\n", 1),
    ("  wire        r_corsia_va = !(p_cattivo || fuori_c);\n", "  wire        r_corsia_va = p_dentro;\n", 1),
    ("    pcis_wready = (ps == P_WDATO) || (w_ultima_corsia && w_corsia_fatta && !p_ultima);\n",
     "    pcis_wready = (ps == P_WDATO) || (p_finisce && !(p_dentro && p_piena[0] && o_req));\n", 1),
    ("p_addr = parola_c[31:0];", "p_addr = parola_c;", 1),
    ("  always_ff @(posedge clk) begin\n    if (rst) begin\n      ps <= P_LIBERO; p_corsia <= '0;",
     "  always_ff @(posedge clk) begin\n    p_riga_dopo <= p_riga + 1; p_fuori_dopo <= p_riga_dopo[57:29] != 0;\n    if (rst) begin\n      p_finisce <= 1'b0;\n      ps <= P_LIBERO; p_corsia <= '0;", 1),
    ("            p_cattivo <= pcis_awburst != INCR || pcis_awsize != SIZE64;\n",
     "            p_cattivo <= pcis_awburst != INCR || pcis_awsize != SIZE64; p_fuori <= pcis_awaddr[63:35] != 0;\n"
     "            p_dentro <= !(pcis_awburst != INCR || pcis_awsize != SIZE64 || pcis_awaddr[63:35] != 0);\n", 1),
    ("            p_cattivo <= pcis_arburst != INCR || pcis_arsize != SIZE64;\n",
     "            p_cattivo <= pcis_arburst != INCR || pcis_arsize != SIZE64; p_fuori <= pcis_araddr[63:35] != 0;\n"
     "            p_dentro <= !(pcis_arburst != INCR || pcis_arsize != SIZE64 || pcis_araddr[63:35] != 0);\n", 1),
    ("p_dati <= pcis_wdata; p_strb <= pcis_wstrb;", "p_dati <= pcis_wdata; for (int i = 0; i < 8; i++) begin p_piena[i] <= &pcis_wstrb[i*8 +: 8]; p_vuota[i] <= ~|pcis_wstrb[i*8 +: 8]; end", 2),
    ("          if (w_corsia_fatta) begin\n            p_corsia <= p_corsia + 1;\n",
     "          if (w_corsia_fatta) begin\n            p_corsia <= p_corsia + 1;\n            p_finisce <= p_corsia == 3'd6 && !p_ultima; p_piena <= p_piena >> 1; p_vuota <= p_vuota >> 1;\n", 1),
    ("p_riga <= p_riga + 1; p_battuta <= p_battuta + 1;", "p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;", 2),
    ("    if (ps == P_WCORSIE && !p_cattivo && !fuori_c && strb_c != 8'hFF && strb_c != 8'h00) err_set[0] = 1'b1;\n",
     "    if (ps == P_WCORSIE && p_dentro && !p_piena[0] && !p_vuota[0]) err_set[0] = 1'b1;\n", 1),
    ("    if (ps == P_WCORSIE && !p_cattivo && fuori_c && strb_c != 8'h00) err_set[1] = 1'b1;\n",
     "    if (ps == P_WCORSIE && !p_cattivo && p_fuori && !p_vuota[0]) err_set[1] = 1'b1;\n", 1),
    ("    if (ps == P_RCORSIE && p_chiede && !p_cattivo && fuori_c) err_set[1] = 1'b1;\n",
     "    if (ps == P_RCORSIE && p_chiede && !p_cattivo && p_fuori) err_set[1] = 1'b1;\n", 1),
    # OCL: which kind of address, in registers together with the address
    ("  logic [31:0] aw_a, w_d, ar_a;\n",
     "  logic [31:0] w_d;\n  logic [5:0]  aw_a, ar_a;                     // di un indirizzo da 0x40 in su che non è un registro della macchina: NESSUNO\n"
     "  logic        aw_macch, ar_macch;             // registro della macchina: con l'indirizzo, così qui si guardano pochi bit\n", 1),
    ("    return a[31:6] == 26'(OCL_MACCH >> 6) && a[1:0] == 2'b00;\n  endfunction\n",
     "    return a[31:6] == 26'(OCL_MACCH >> 6) && a[1:0] == 2'b00;\n  endfunction\n"
     "  localparam logic [5:0] NESSUNO = 6'h3F;      // nessun registro sta qui: tutti sono a multipli di 4\n"
     "  function automatic logic [5:0] basso(input logic [31:0] a);\n"
     "    return a[31:6] == 26'(OCL_MACCH >> 6) && a[1:0] == 2'b00 || a[31:6] == 0 ? a[5:0] : NESSUNO;\n"
     "  endfunction\n", 1),
    ("aw_ok <= 1'b1; aw_a <= ocl_awaddr;", "aw_ok <= 1'b1; aw_a <= basso(ocl_awaddr); aw_macch <= e_macch(ocl_awaddr);", 1),
    ("ar_ok <= 1'b1; ar_a <= ocl_araddr;", "ar_ok <= 1'b1; ar_a <= basso(ocl_araddr); ar_macch <= e_macch(ocl_araddr);", 1),
    ("aw_a == OCL_ERRORI)", "!aw_macch && aw_a == OCL_ERRORI[5:0])", 1),
    ("aw_a == OCL_RST_CORE &&", "!aw_macch && aw_a == OCL_RST_CORE[5:0] &&", 1),
    ("((e_macch(aw_a) &&", "((aw_macch &&", 1), ("(aw_a == OCL_IND_CMD &&", "(!aw_macch && aw_a == OCL_IND_CMD[5:0] &&", 1),
    ("            if (e_macch(aw_a)) begin\n", "            if (aw_macch) begin\n", 1), ("            if (e_macch(ar_a)) begin\n", "            if (ar_macch) begin\n", 1),
    *[(f"              {r}: ", f"              {r}[5:0]: ", n) for r, n in (('OCL_IND_ADDR', 2), ('OCL_IND_WLO', 2), ('OCL_IND_WHI', 2), ('OCL_RST_CORE', 2), ('OCL_IND_CMD', 1), ('OCL_ID', 1),
                                                                           ('OCL_VERSIONE', 1), ('OCL_ERRORI', 1), ('OCL_PAROLE', 1), ('OCL_IND_RLO', 1), ('OCL_IND_RHI', 1))],
]


def shorter(s, changes=CHANGES[1:]):
    for old, new, times in changes:
        if s.count(old) != times:
            raise SystemExit(f'fnx4_cl.sv has changed: this text is there {s.count(old)} times and not {times}: {old!r}')
        s = s.replace(old, new)
    for gone in ('p_strb', 'strb_c', 'fuori_c', 'w_ultima_corsia'):
        assert gone not in s, gone
    return s


def bridge():
    with open(TODAY, encoding='utf-8') as f:
        return shorter(f.read(), CHANGES)


if __name__ == '__main__':
    with open(TODAY, encoding='utf-8') as f:
        if CHANGES[1][0] not in f.read():                            # after the graft the bridge of the circuit is already the short one, and fai_ponte.py writes it with shorter()
            print('core-v4-shell/rtl/fnx4_cl.sv already has the shorter paths: `core-v4-shell/fai_ponte.py --controlla` checks it')
            sys.exit(0)
    if '--check' in sys.argv:
        good = os.path.exists(MINE) and open(MINE, encoding='utf-8').read() == bridge()
        print('rtl/fnx4_cl.sv: the right one' if good else 'rtl/fnx4_cl.sv is NOT the one of make_bridge.py')
        sys.exit(not good)
    new = bridge()                                                   # before the file is opened: if it stops, the one of today stays
    with open(MINE, 'w', encoding='utf-8') as f:
        f.write(new)
