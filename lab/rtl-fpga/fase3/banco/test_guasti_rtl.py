"""Guasti messi apposta nel core RTL (fase 3, P7; PROGETTO-fase3.md §3): ognuno deve essere preso dalle prove.

Per ogni guasto: una copia dei sorgenti RTL (e del banco N4, e di banco.cpp) in una cartella temporanea con una sola
riga cambiata, una libreria del banco costruita da quella copia, poi le prove: programmi a caso su un toro 3 × 3
(L = 6, due Vcycle ciascuno) e le prove di N1 (`test_n1.py`). Il guasto è preso se una prova si ferma (differenza
col modello, errore della macchina, prova fallita). Un guasto che non compila è un errore della lista, non un guasto
preso. Le stesse prove, senza guasti, devono passare (prima riga).
Uso: python test_guasti_rtl.py [--programmi 40] [--solo TESTO] [--parte K/N]
(--parte: solo i guasti K, K + N, K + 2N, ... dell'elenco, da 0; per dividere la prova fra più processi)
"""
import argparse
import os
import shutil
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera  # noqa: E402
import rtl  # noqa: E402
import test_n1  # noqa: E402

C, N, M, B, RF = 'fnx_core.sv', 'fnx_nodo.sv', 'fnx_macchina.sv', 'banco.cpp', 'rf_diviso_rete256_lutram.v'
GUASTI = {
    # istruzioni (una per ognuna delle 26)
    'SET': (C, "SET:   alu = {1'b0, s1_imm};", "SET:   alu = {1'b0, s1_imm ^ 16'h1};"),
    'ADD senza riporto': (C, "ADD:   alu = {1'b0, A} + {1'b0, B};", "ADD:   alu = {1'b0, A + B};"),
    'ADDC senza C[c]': (C, "ADDC:  alu = {1'b0, A} + {1'b0, B} + {16'b0, Cc};", "ADDC:  alu = {1'b0, A} + {1'b0, B};"),
    'SUB prestito': (C, "SUB:   alu = {({1'b0, A} < {1'b0, B}), A - B};", "SUB:   alu = {({1'b0, A} <= {1'b0, B}), A - B};"),
    'SUBB senza C[c] nel valore': (C, "A - B - {15'b0, Cc}};", "A - B};"),
    'GETC dal registro c': (C, "GETC:  alu = {16'b0, rd0[16]};", "GETC:  alu = {16'b0, rd2[16]};"),
    'MUL bit spostati': (C, "MUL:   alu = {1'b0, prod[15:0]};", "MUL:   alu = {1'b0, prod[16:1]};"),
    'MULH bit spostati': (C, "MULH:  alu = {1'b0, prod[31:16]};", "MULH:  alu = {1'b0, prod[30:15]};"),
    'AND come OR': (C, "AND_:  alu = {1'b0, A & B};", "AND_:  alu = {1'b0, A | B};"),
    'OR come XOR': (C, "OR_:   alu = {1'b0, A | B};", "OR_:   alu = {1'b0, A ^ B};"),
    'XOR come OR': (C, "XOR_:  alu = {1'b0, A ^ B};", "XOR_:  alu = {1'b0, A | B};"),
    'SHL con il k di FSHR': (C, "SHL:   alu = {1'b0, A << s1_k};", "SHL:   alu = {1'b0, A << s1_k2};"),
    'SHR con segno': (C, "SHR:   alu = {1'b0, A >> s1_k};", "SHR:   alu = {1'b0, $signed(A) >>> s1_k};"),
    'SRA senza segno': (C, "SRA:   alu = {1'b0, $signed(A) >>> s1_k};", "SRA:   alu = {1'b0, A >> s1_k};"),
    'FSHR parole scambiate': (C, "dop = {B, A} >> s1_k2;", "dop = {A, B} >> s1_k2;"),
    'SLICE maschera': (C, "16'((17'h1 << s1_w) - 17'h1)", "16'((17'h1 << s1_w) - 17'h2)"),
    'SEQ rovescio': (C, "SEQ:   alu = {16'b0, A == B};", "SEQ:   alu = {16'b0, A != B};"),
    'SLTU minore o uguale': (C, "SLTU:  alu = {16'b0, A < B};", "SLTU:  alu = {16'b0, A <= B};"),
    'SLTS senza segno': (C, "SLTS:  alu = {16'b0, $signed(A) < $signed(B)};", "SLTS:  alu = {16'b0, A < B};"),
    'MUX bit 1': (C, "MUX:   alu = {1'b0, Cv[0] ? A : B};", "MUX:   alu = {1'b0, Cv[1] ? A : B};"),
    'LUT ingressi scambiati': (C, "lut_o[i] = tl[{D[i], Cv[i], B[i], A[i]}];", "lut_o[i] = tl[{D[i], B[i], Cv[i], A[i]}];"),
    'LLD valore': (C, "(st_t[2] == 3'd2) ? {1'b0, mem_q} : st_val[2];", "(st_t[2] == 3'd2) ? {1'b0, mem_q ^ 16'h1} : st_val[2];"),
    'LST senza predicato': (C, "(tu == 3'd3 && st_pr[U])", "(tu == 3'd3)"),
    'LST valore di a': (C, "(s1_op == LST) ? {1'b0, B} : alu;", "(s1_op == LST) ? {1'b0, A} : alu;"),
    'SEND registro d\'arrivo': (C, "inj_rd <= st_rd[U];", "inj_rd <= st_rd[U] ^ 8'h1;"),
    'SEND core d\'arrivo': (C, "SEND:  begin t1 = 3'd4; chi1 = {5'b0, s1_core}; end", "SEND:  begin t1 = 3'd4; chi1 = {5'b0, s1_core ^ 11'h1}; end"),
    'XSEND casella': (C, "xb[xn[XB-1:0]] <= {st_chi[U], vu[15:0]};", "xb[xn[XB-1:0]] <= {st_chi[U] ^ 16'h1, vu[15:0]};"),
    'XSEND non contato': (C, "xn <= xn + 1'b1; end", "xn <= xn; end"),
    'NOP un ciclo in più': (C, "? coda[c_testa][47:32] : 16'd1;", "? coda[c_testa][47:32] + 16'd1 : 16'd1;"),
    # tempi
    'scrittura un ciclo prima': (C, "localparam int U = NS - 1;", "localparam int U = NS - 2;"),
    'riporto non scritto nel banco': (C, "wep = (tu == 3'd1); wap = st_chi[U][10:0]; wdp = vu;", "wep = (tu == 3'd1); wap = st_chi[U][10:0]; wdp = {1'b0, vu[15:0]};"),
    'coda del programma corta': (C, "(credito < 3'd4)", "(credito < 3'd1)"),
    'preparazione corta': (M, "parameter int NPREP = 4", "parameter int NPREP = 2"),
    'Vcycle un ciclo più corto': (M, "if (ciclo == vcpl - 1) begin", "if (ciclo == vcpl - 2) begin"),
    'LLD all\'indirizzo sbagliato': (C, "wire [15:0] m_ra = corre ? ind : {1'b0, h_off[14:0]};", "wire [15:0] m_ra = corre ? st_chi[2] : {1'b0, h_off[14:0]};"),
    # rete
    'arrivo a sé stesso perso': (N, "assign a_v = attivo && (la || xa || ya);", "assign a_v = attivo && (xa || ya);"),
    'collegamento x: solo messaggi nuovi': (N, "ox_v <= attivo && (lx || xx);", "ox_v <= attivo && lx;"),
    'collegamento y: niente da y-1': (N, "oy_v <= attivo && (ly || xy || yy);", "oy_v <= attivo && (ly || xy);"),
    'messaggio da muovere in x e in y perso': (N, "wire lx = l_v && serve_x(l_dst);", "wire lx = l_v && serve_x(l_dst) && !serve_y(l_dst);"),
    'giro del toro sbagliato': (M, "localparam int NXM = ((X + NX - 1) % NX) + Y * NX;", "localparam int NXM = ((X + NX + 1) % NX) + Y * NX;"),
    'arrivo con il valore di x-1': (N, "assign a_val = la ? l_val : (xa ? ix_val : iy_val);", "assign a_val = la ? l_val : ix_val;"),
    'scontro sul collegamento x non segnalato': (N, "assign e_x = attivo && lx && xx;", "assign e_x = 1'b0;"),
    'scontro sul collegamento y non segnalato': (N, "assign e_y = attivo && (32'(ly) + 32'(xy) + 32'(yy) > 1);",
                                                 "assign e_y = 1'b0;"),
    'due arrivi non segnalati': (N, "assign e_arr = attivo && (32'(la) + 32'(xa) + 32'(ya) > 1);", "assign e_arr = 1'b0;"),
    # banco dei registri (copia temporanea del file di N4: il file vero non si tocca)
    'banco: copia 1 non scritta': (RF, "copia_bram_256 #(11) cp1 (clk, wep, wap, wdp, ra1, p1);", "copia_bram_256 #(11) cp1 (clk, 1'b0, wap, wdp, ra1, p1);"),
    'banco: parte della rete letta dalla pipeline': (RF, "assign rd2 = s2 ? n2 : p2;", "assign rd2 = p2;"),
    # porta dell'host (N1)
    'host: comando in corsa non fermato': (M, "wire cmd_core = h_req && !macch && !occupato;", "wire cmd_core = h_req && !macch;"),
    'host: errore in corsa non acceso': (M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);", "wire cmd_vietato = 1'b0;"),
    'host: lettura dei registri senza riporto': (C, "2'd0: h_rd = {47'b0, rd0};", "2'd0: h_rd = {48'b0, rd0[15:0]};"),
    'host: registri alti nella parte sbagliata': (C, "wire h_alta = h_off[10:8] == 3'b111;", "wire h_alta = h_off[10:9] == 2'b11;"),
    'host: programma scritto male': (C, "im[h_off[PB-1:0]] <= h_wd;", "im[h_off[PB-1:0]] <= h_wd ^ 64'h1;"),
    'host: memoria letta all\'indirizzo dopo': (C, "wire [15:0] m_ra = corre ? ind : {1'b0, h_off[14:0]};", "wire [15:0] m_ra = corre ? ind : {1'b0, h_off[14:0]} + 16'd1;"),
    'host: tabella scritta male': (C, "tab[h_off[4:0]] <= h_wd[15:0];", "tab[h_off[4:0]] <= h_wd[15:0] ^ 16'h8000;"),
    'host: lunghezza del programma': (C, "plen <= h_wd[PB:0];", "plen <= h_wd[PB:0] - 1'b1;"),
    'host: buffer XSEND letto al posto dopo': (C, "q_ctl <= {32'b0, xb[h_off[XB-1:0]]};", "q_ctl <= {32'b0, xb[h_off[XB-1:0] + 1'b1]};"),
    'host: buffer XSEND non azzerato': (C, "if (prep_inizio) xn <= '0;", "if (1'b0) xn <= '0;"),
    'host: registri della macchina scritti in corsa senza errore': (M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
                                                                   "wire cmd_vietato = h_req && occupato && !macch;"),
    'host: lettura di un core in corsa senza errore': (M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
                                                      "wire cmd_vietato = h_req && occupato && h_we;"),
    'host: VCPL scritto anche in corsa': (M, "if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd0) vcpl",
                                         "if (h_req && macch && h_we && h_addr[3:0] == 4'd0) vcpl"),
    'host: errori spenti anche in corsa': (M, "(h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd3)",
                                          "(h_req && macch && h_we && h_addr[3:0] == 4'd3)"),
    'host: ciclo letto male': (M, "4'd4: q_reg <= {32'b0, ciclo};", "4'd4: q_reg <= {32'b0, ciclo + 32'd1};"),
    'host: stato 1 anche in corsa': (M, "4'd2: q_reg <= {62'b0, stato};",
                                    "4'd2: q_reg <= {62'b0, (stato == CORSA) ? 2'd1 : stato};"),
    'host: avvio scritto in corsa senza errore': (M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
                                                 "wire cmd_vietato = h_req && occupato && (!macch || (h_we && h_addr[3:0] != 4'd1));"),
    'host: lettura di un core in preparazione senza errore': (
        M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
        "wire cmd_vietato = h_req && occupato && ((!macch && (stato == CORSA || h_we)) || (macch && h_we));"),
    'host: VCPL scritto in preparazione': (M, "if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd0) vcpl",
                                          "if (h_req && macch && h_we && stato != CORSA && h_addr[3:0] == 4'd0) vcpl"),
    'host: errori spenti in preparazione': (M, "(h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd3)",
                                           "(h_req && macch && h_we && stato != CORSA && h_addr[3:0] == 4'd3)"),
    'host: errori letti 0 in corsa': (M, "4'd3: q_reg <= {59'b0, err};", "4'd3: q_reg <= occupato ? 64'b0 : {59'b0, err};"),
    'host: Vcycle fatti letti 0 in corsa': (M, "4'd5: q_reg <= {32'b0, nvc};",
                                           "4'd5: q_reg <= occupato ? 64'b0 : {32'b0, nvc};"),
    'host: scrittura degli errori che spegne tutto': (M, "? h_wd[4:0] : 5'b0", "? 5'h1F : 5'b0"),
    'host: Vcycle con VCPL 0 non contato': (M, "if (vcpl == 0) begin stato <= FERMO; nvc <= nvc + 1; end",
                                           "if (vcpl == 0) begin stato <= FERMO; end"),
    'host: buffer XSEND letto in ordine rovescio': (C, "q_ctl <= {32'b0, xb[h_off[XB-1:0]]};",
                                                   "q_ctl <= {32'b0, xb[XB'(xn - 1'b1) - h_off[XB-1:0]]};"),
    'host: memoria scritta anche oltre W': (C, "if (m_we && m_wa < 16'(W)) mem", "if (m_we) mem"),
    'host: core senza memoria che non legge 0': (C, "assign mem_q = 16'd0;", "assign mem_q = 16'd1;"),
    'host: avvio scritto in preparazione senza errore': (
        M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
        "wire cmd_vietato = h_req && occupato && (!macch || (h_we && !(stato == PREP && h_addr[3:0] == 4'd1)));"),
    'host: registri 4-15 della macchina scritti in corsa senza errore': (
        M, "wire cmd_vietato = h_req && occupato && (!macch || h_we);",
        "wire cmd_vietato = h_req && occupato && (!macch || (h_we && h_addr[3:0] < 4'd4));"),
    'host: errori letti 0 in preparazione': (M, "4'd3: q_reg <= {59'b0, err};",
                                            "4'd3: q_reg <= (stato == PREP) ? 64'b0 : {59'b0, err};"),
    'host: Vcycle fatti letti 0 in preparazione': (M, "4'd5: q_reg <= {32'b0, nvc};",
                                                  "4'd5: q_reg <= (stato == PREP) ? 64'b0 : {32'b0, nvc};"),
    'host: ciclo azzerato all\'avvio': (M, "FERMO: if (avvio) begin stato <= PREP; pcnt <= '0; end",
                                      "FERMO: if (avvio) begin stato <= PREP; pcnt <= '0; ciclo <= '0; end"),
    'host: Vcycle fatti scritti a motore fermo': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd5) nvc <= h_wd[31:0];"),
    'host: programma letto senza il bit 63': (C, "2'd2: h_rd = im_q;", "2'd2: h_rd = {1'b0, im_q[62:0]};"),
    'host: ciclo non azzerato dal reset': (M, "stato <= FERMO; vcpl <= '0; ciclo <= '0;",
                                          "stato <= FERMO; vcpl <= '0; ciclo <= 32'd7;"),
    'host: ciclo non azzerato da un Vcycle con VCPL 0': (M, "if (vcpl == 0) begin stato <= FERMO; nvc <= nvc + 1; end",
        "if (vcpl == 0) begin stato <= FERMO; nvc <= nvc + 1; ciclo <= ciclo; end"),
    'host: ciclo scritto in corsa': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd4) ciclo <= h_wd[31:0];"),
    'host: stato scritto in corsa': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd2) stato <= h_wd[1:0];"),
    'host: Vcycle fatti scritti in corsa': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd5) nvc <= h_wd[31:0];"),
    'host: avvio in corsa che fa ripartire la preparazione': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && occupato && h_addr[3:0] == 4'd1) begin stato <= PREP; pcnt <= '0; end"),
    'host: scrittura nel numero degli XSEND che cambia la lunghezza': (C, "else if (h_off == 18'd32) plen <= h_wd[PB:0];",
        "else if (h_off == 18'd32 || h_off == 18'd33) plen <= h_wd[PB:0];"),
    'host: scrittura nel buffer degli XSEND che cambia la tabella': (C, "if (h_off[17:5] == 0) tab[h_off[4:0]] <= h_wd[15:0];",
        "if (h_off[17:5] == 0 || h_off >= 18'd4096) tab[h_off[4:0]] <= h_wd[15:0];"),
    'host: registri 6-15 della macchina letti non 0': (M, "default: q_reg <= '0;", "default: q_reg <= {32'b0, vcpl};"),
    'host: registro 9 della macchina letto come VCPL': (M, "default: q_reg <= '0;",
                                                       "4'd9: q_reg <= {32'b0, vcpl};\n      default: q_reg <= '0;"),
    'host: ciclo letto in preparazione come VCPL - 1': (M, "4'd4: q_reg <= {32'b0, ciclo};",
        "4'd4: q_reg <= (stato == PREP) ? {32'b0, vcpl - 32'd1} : {32'b0, ciclo};"),
    'host: programma scritto anche a motore non fermo': (M, "wire cmd_core = h_req && !macch && !occupato;",
        "wire cmd_core = h_req && !macch && (!occupato || (h_we && h_addr[19:18] == 2'd2));"),
    'host: avvio solo con il bit 0 a 1': (M, "wire avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1;",
        "wire avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1 && h_wd[0];"),
    'host: avvio solo con il valore 1': (M, "wire avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1;",
        "wire avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1 && h_wd == 64'd1;"),
    'host: avvio letto come VCPL': (M, "default: q_reg <= '0;", "4'd1: q_reg <= {32'b0, vcpl};\n      default: q_reg <= '0;"),
    'host: avvio letto come VCPL solo a motore fermo': (M, "default: q_reg <= '0;", "4'd1: q_reg <= occupato ? 64'b0 : {32'b0, vcpl};\n      default: q_reg <= '0;"),
    'host: tabella scritta anche nel buffer degli XSEND': (C, "if (prep_inizio) xn <= '0;",
        "if (h_v && h_we && h_sp == 2'd3 && h_off[17:5] == 0) xb[h_off[4:0]] <= {16'b0, h_wd[15:0]};\n    if (prep_inizio) xn <= '0;"),
    'host: ciclo scritto a motore fermo': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd4) ciclo <= h_wd[31:0];"),
    'host: stato scritto a motore fermo': (M, "vcpl <= h_wd[31:0];",
        "vcpl <= h_wd[31:0];\n      if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd2) stato <= h_wd[1:0];"),
    'host: VCPL non scritto': (M, "vcpl <= h_wd[31:0];", "vcpl <= vcpl;"),
    # larghezza dei campi (ISA §7): un campo tagliato si vede solo con valori grandi (programmi lunghi, memorie grandi,
    # 64 core, caselle e registri alti, NOP lunghi: le prove in `prove` qui sotto)
    'campo: indirizzo del programma su 11 bit': (C, "assign im_ra = pc[PB-1:0];", "assign im_ra = {1'b0, pc[PB-2:0]};"),
    'campo: base su 6 bit': (C, "s1_base <= testa[14:0];", "s1_base <= {9'b0, testa[5:0]};"),
    'campo: casella su 6 bit': (C, "s1_slot <= testa[36:21];", "s1_slot <= {10'b0, testa[26:21]};"),
    'campo: casella su 8 bit': (C, "s1_slot <= testa[36:21];", "s1_slot <= {8'b0, testa[28:21]};"),
    'campo: core d\'arrivo su 4 bit': (C, "SEND:  begin t1 = 3'd4; chi1 = {5'b0, s1_core}; end",
                                     "SEND:  begin t1 = 3'd4; chi1 = {12'b0, s1_core[3:0]}; end"),
    'campo: NOP n su 8 bit': (C, "? coda[c_testa][47:32] : 16'd1;", "? {8'b0, coda[c_testa][39:32]} : 16'd1;"),
    'campo: NOP n su 9 bit': (C, "? coda[c_testa][47:32] : 16'd1;", "? {7'b0, coda[c_testa][40:32]} : 16'd1;"),
    'campo: NOP n su 15 bit': (C, "? coda[c_testa][47:32] : 16'd1;", "? {1'b0, coda[c_testa][46:32]} : 16'd1;"),
    'buffer degli XSEND di 256 voci': (C, "parameter int XD = 4096", "parameter int XD = 256"),
    'Vcycle un ciclo più lungo': (M, "if (ciclo == vcpl - 1) begin", "if (ciclo == vcpl) begin"),
    'campo: registro d\'arrivo su 6 bit': (C, "st_rd[2] <= s1_rd[7:0];", "st_rd[2] <= {2'b0, s1_rd[5:0]};"),
    # banco di prova
    'banco: core senza memoria non controllato': (B, "if ((op == 21 || op == 22) && !mem_c(c))", "if (false)"),
}


def prepara(cartella, guasto):
    nomi = {os.path.basename(p): p for p in ORIG_RTL + [ORIG_BANCO]}
    nuovi = {}
    for n, p in nomi.items():
        q = os.path.join(cartella, n)
        shutil.copy(p, q)
        nuovi[n] = q
    if guasto:
        f, vecchio, nuovo = guasto
        testo = open(nuovi[f]).read()
        if testo.count(vecchio) != 1:
            raise SystemExit(f'guasto non applicabile: "{vecchio}" compare {testo.count(vecchio)} volte in {f}')
        open(nuovi[f], 'w').write(testo.replace(vecchio, nuovo))
    rtl.SORGENTI_RTL = [nuovi[os.path.basename(p)] for p in ORIG_RTL]
    rtl.BANCO_CPP = nuovi['banco.cpp']
    rtl._LIBRERIE.clear()


# programmi a caso per i campi larghi: (seme, NX, NY, W, VCPL)
# (778004: più di 2.048 parole; 778001: 5 NOP lunghi; insieme coprono ogni voce di genera.Copertura.LARGHE)
LARGHI = [(778004, 1, 1, 32768, 4000), (778001, 1, 1, 32768, 4000), (778002, 2, 2, 32768, None),
          (778003, 8, 8, 64, None)]


def prove(programmi):
    casi = [(777000 + n, 3, 3, 64, None) for n in range(programmi)] + LARGHI
    cop = genera.Copertura()
    for seme, NX, NY, W, V in casi:
        g = genera.Generatore(seme, NX, NY, 6, W=W, vcpl=V)
        p = g.programma()
        cop.update(g.ultima)
        m = rtl.Macchina(p)
        for _ in range(2):
            m.scrivi_ingressi(g.valori_ingressi())
            m.vcycle()
    manca = [v for v in cop.LARGHE if not cop[v]]
    assert not manca, f'prove dei guasti: campi larghi non coperti {manca}'
    for nome, f in vars(test_n1).items():
        if nome.startswith('prova_'):
            f()


def bit_coda_vuota(cartella):
    """il bit 4 degli errori (coda del programma vuota) non si accende con nessun programma: qui si controlla che lo
    accenda il guasto "coda del programma corta" (un Vcycle del solo RTL con la porta dell'host)."""
    prepara(cartella, GUASTI['coda del programma corta'])
    g = genera.Generatore(777000, 3, 3, 6, W=64)
    m = rtl.Macchina(g.programma())
    m.scrivi_host(0, test_n1.A_AVVIO, 1)
    while m.leggi_host(0, test_n1.A_STATO) != 0:
        pass
    e = m.leggi_host(0, test_n1.A_ERR)
    assert e & 0b10000, f'bit 4 non acceso dal guasto "coda del programma corta" (errori {e:#07b})'
    print(f'bit 4 (coda vuota): acceso dal guasto "coda del programma corta" (errori {e:#07b})', flush=True)


ORIG_RTL = list(rtl.SORGENTI_RTL)
ORIG_BANCO = rtl.BANCO_CPP


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--programmi', type=int, default=40)
    a.add_argument('--solo')
    a.add_argument('--parte', default='0/1')
    a = a.parse_args()
    k_parte, n_parti = (int(x) for x in a.parte.split('/'))
    scelti = [(k, v) for k, v in GUASTI.items() if not a.solo or a.solo in k]
    elenco = [(None, None)] + scelti[k_parte::n_parti]
    presi, non_presi = 0, []
    t0 = time.time()
    with tempfile.TemporaryDirectory() as d:
        os.environ['FNXR_CARTELLA'] = os.path.join(d, 'costruito')
        rtl.CARTELLA = os.environ['FNXR_CARTELLA']
        for nome, g in elenco:
            prepara(d, g)
            try:
                prove(a.programmi)
                esito = None
            except RuntimeError as e:
                if 'Verilator fallito' in str(e) or 'compilazione' in str(e):
                    raise SystemExit(f'il guasto "{nome}" non compila:\n{str(e)[-2000:]}')
                esito = f'RuntimeError {e}'
            except (rtl.DifferenzaRTL, AssertionError) as e:      # un errore del modello o del generatore non conta
                esito = f'{type(e).__name__}: {str(e)[:160]}'
            if nome is None:
                if esito:
                    raise SystemExit(f'le prove senza guasti non passano: {esito}')
                print('senza guasti: tutte le prove passano', flush=True)
                continue
            if esito:
                presi += 1
                print(f'preso     {nome}  ({esito})', flush=True)
            else:
                non_presi.append(nome)
                print(f'NON PRESO {nome}', flush=True)
        if k_parte == 0 and not a.solo:
            bit_coda_vuota(d)
    print(f'test_guasti_rtl: {len(elenco) - 1} guasti, {presi} presi, {len(non_presi)} non presi {non_presi} '
          f'({time.time() - t0:.0f} s)')
    return 1 if non_presi else 0


if __name__ == '__main__':
    sys.exit(main())
