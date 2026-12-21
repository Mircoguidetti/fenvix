"""Guasti messi apposta nel core RTL (fase 3, P7; PROGETTO-fase3.md §3): ognuno deve essere preso dalle prove.

Per ogni guasto: una copia dei sorgenti RTL (e del banco N4, e di banco.cpp) in una cartella temporanea con una sola
riga cambiata, una libreria del banco costruita da quella copia, poi le prove: programmi a caso su un toro 3 × 3
(L = 6, due Vcycle ciascuno) e le prove di N1 (`test_n1.py`). Il guasto è preso se una prova si ferma (differenza
col modello, errore della macchina, prova fallita). Un guasto che non compila è un errore della lista, non un guasto
preso. Le stesse prove, senza guasti, devono passare (prima riga).
Uso: python test_guasti_rtl.py [--programmi 40] [--solo TESTO]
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
    'host: VCPL non scritto': (M, "vcpl <= h_wd[31:0];", "vcpl <= vcpl;"),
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


def prove(programmi):
    for n in range(programmi):
        g = genera.Generatore(777000 + n, 3, 3, 6, W=64)
        p = g.programma()
        m = rtl.Macchina(p)
        for _ in range(2):
            m.scrivi_ingressi(g.valori_ingressi())
            m.vcycle()
    for nome, f in vars(test_n1).items():
        if nome.startswith('prova_'):
            f()


ORIG_RTL = list(rtl.SORGENTI_RTL)
ORIG_BANCO = rtl.BANCO_CPP


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--programmi', type=int, default=40)
    a.add_argument('--solo')
    a = a.parse_args()
    elenco = [(None, None)] + [(k, v) for k, v in GUASTI.items() if not a.solo or a.solo in k]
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
            except (rtl.DifferenzaRTL, AssertionError, rtl.ErroreModello, ValueError) as e:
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
    print(f'test_guasti_rtl: {len(elenco) - 1} guasti, {presi} presi, {len(non_presi)} non presi {non_presi} '
          f'({time.time() - t0:.0f} s)')
    return 1 if non_presi else 0


if __name__ == '__main__':
    sys.exit(main())
