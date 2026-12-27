"""Guasti messi apposta nel RTL v4: si cambia una riga alla volta e almeno una prova di `prove4.py` se ne deve accorgere.

Per ogni guasto: una copia di `rtl/` con una riga cambiata, le librerie costruite da lì, e le prove in fila finché una
fallisce. Un guasto che non compila, o il cui testo non c'è più esattamente una volta, è un errore della lista. Senza
guasti le stesse prove passano (prima riga).

Uso: python3 guasti4.py [--processi 4] [--solo TESTO]
"""
import argparse
import multiprocessing
import multiprocessing.connection
import os
import shutil
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, 'modello'), os.path.join(QUI, 'banco')]
import prove4 as P  # noqa: E402
import rtl4  # noqa: E402

A, C, S, R, K, M = (f'fnx4_{x}.sv' for x in ('alu', 'core', 'passo', 'raccolta', 'consegna', 'macchina'))
GUASTI = {
    # ------------------------------------------------ istruzioni
    'SET': (A, "{1'b0, s1_imm};", "{1'b0, s1_imm ^ 16'h1};"),
    'ADD senza riporto': (A, "ADD:   alu = {1'b0, A} + {1'b0, B};", "ADD:   alu = {1'b0, A + B};"),
    'ADDC senza C[c]': (A, "+ {1'b0, B} + {16'b0, Cc};", "+ {1'b0, B};"),
    'SUB prestito': (A, "{({1'b0, A} < {1'b0, B}), A - B}", "{({1'b0, A} <= {1'b0, B}), A - B}"),
    'SUBB senza C[c]': (A, "A - B - {15'b0, Cc}};", "A - B};"),
    'GETC dal registro c': (A, "{16'b0, rd0[16]}", "{16'b0, rd2[16]}"),
    'MUL bit spostati': (A, "prod[15:0]", "prod[16:1]"),
    'MULH bit spostati': (A, "prod[31:16]", "prod[30:15]"),
    'AND come OR': (A, "A & B}", "A | B}"),
    'OR come XOR': (A, "OR_:   alu = {1'b0, A | B}", "OR_:   alu = {1'b0, A ^ B}"),
    'SHL con il k di FSHR': (A, "A << s1_k}", "A << s1_k2}"),
    'SRA senza segno': (A, "$signed(A) >>> s1_k", "A >> s1_k"),
    'FSHR parole scambiate': (A, "{B, A} >> s1_k2", "{A, B} >> s1_k2"),
    'SLICE maschera': (A, "s1_w) - 17'h1", "s1_w) - 17'h2"),
    'SLTU minore o uguale': (A, "A < B};\n      SLTS", "A <= B};\n      SLTS"),
    'SLTS senza segno': (A, "$signed(A) < $signed(B)", "A < B"),
    'MUX bit 1': (A, "Cv[0] ? A : B", "Cv[1] ? A : B"),
    'LUT ingressi scambiati': (A, "{D[i], Cv[i], B[i], A[i]}", "{D[i], B[i], Cv[i], A[i]}"),
    'LLD prende la ALU': (C, "(st_t[M] == 3'd2) ? {1'b0, mem_v} : ", ""),
    'XRCV prende la ALU': (C, "(st_t[F] == 3'd6) ? {1'b0, cas_v} : ", ""),
    'LST senza predicato': (C, "t1 = v2[0] ? 3'd3 : 3'd0", "t1 = 3'd3"),
    'LST valore di a': (C, "{1'b0, v1[15:0]} : alu", "{1'b0, v0[15:0]} : alu"),
    'SEND registro': (C, "inj_rd <= st_rd[U]", "inj_rd <= st_rd[U] ^ 8'h1"),
    'XSEND come NOP': (C, "XSEND: t1 = 3'd5", "XSEND: t1 = 3'd0"),
    # ------------------------------------------------ zone doppie
    'Rd compreso': (C, "{1'b0, r} < rd_doppi", "{1'b0, r} <= rd_doppi"),
    'Rnd compreso': (C, "{1'b0, r[7:0]} < rnd", "{1'b0, r[7:0]} <= rnd"),
    'zona della rete mai doppia': (C, "r[10:8] == 3'b111 && {1'b0", "1'b0 && {1'b0"),
    'campo a: anche SET': (C, "op != NOP && op != SET && op != XRCV", "op != NOP && op != XRCV"),
    'campo a: anche XRCV': (C, "op != SET && op != XRCV", "op != SET"),
    'campo b: anche SLICE': (C, "op == SRA || op == SLICE ||", "op == SRA ||"),
    'campo b: anche SEND': (C, "\n                                   op == SEND || op == XSEND)", " op == XSEND)"),
    'campo c: non la LST': (C, "op == MUX || op == LST || op == LUT", "op == MUX || op == LUT"),
    'campo c: non la MUX': (C, "op == SUBB || op == MUX", "op == SUBB"),
    'campo d mai': (C, "registri[0] = op == LUT", "registri[0] = 1'b0"),
    'parità di partenza': (C, "par <= ~j0", "par <= 1'b1"),
    'parità mai girata': (C, "(togli && prossima.primo) ? ~par : par", "par"),
    'parità in ritardo di un periodo': (C, "prossima.gira & {5{par_n}}", "prossima.gira & {5{par}}"),
    'XRCV: copia sbagliata': (C, "{s1_imm[5 +: CB-1], s1_par}", "{s1_imm[5 +: CB-1], ~s1_par}"),
    # ------------------------------------------------ periodi attaccati, pausa
    'il programma non riparte': (C, "pc <= ultima_pc ? '0 : pc + 1'b1", "pc <= pc + 1'b1"),
    'la prima parola non aspetta il periodo': (C, "(c_n != 0) && (inizia || !prossima.primo)", "(c_n != 0)"),
    'coda del programma corta': (C, "(credito < 3'd4)", "(credito < 3'd1)"),
    'coda del programma lunga': (C, "(credito < 3'd4)", "(credito < 3'd5)"),
    'NOP un ciclo in più': (C, "prossima.w[47:32] : 16'd1", "prossima.w[47:32] + 16'd1 : 16'd1"),
    'NOP scorre in pausa': (C, "else if (av) resto", "else resto"),
    'emette in pausa': (C, "s1_v <= av && testa_v", "s1_v <= testa_v"),
    'carica in pausa': (C, "wire        carica = prep_fine || (av && fine_testa)", "wire        carica = prep_fine || fine_testa"),
    'pausa di un ciclo solo': (S, "(HMAX > 1) ? HMAX - 1 : 0", "0"),
    'pausa: il conto non si carica': (S, "in_pausa <= 1'b1; p_cnt <= 16'(PAUSA);", "in_pausa <= 1'b1;"),
    'fine del periodo un ciclo prima': (S, "t == vcpl - 1'b1", "t == vcpl - 2'd2"),
    'preparazione corta': (S, "NPREP = 4", "NPREP = 3"),
    'coda degli XSEND: non si toglie': (C, "x_r + {{XB{1'b0}}, x_togli}", "x_r"),
    # ------------------------------------------------ passo: agenda, crediti, fermata, scolo
    'scadenza ignorata': (S, "(pronti[lv] != 0)", "1'b1"),
    'credito ignorato': (S, "occupati[lv] < q_max", "1'b1"),
    'credito: Q + 1': (S, "occupati[lv] < q_max", "occupati[lv] <= q_max"),
    'stato non dato per buono nel primo periodo': (S, "(primo_giro && !e_ingresso) || (pronti", "(pronti"),
    'stato mai aspettato': (S, "if (passa && ultima) primo_giro <= 1'b0;", ""),
    'ingressi dati per buoni nel primo periodo': (S, "(primo_giro && !e_ingresso) || (pronti", "primo_giro || (pronti"),
    'ingressi fermi aspettati': (S, "(e_ingresso && fermi) || (primo", "(primo"),
    'ingressi mai aspettati': (S, "(e_ingresso && fermi) || (primo", "e_ingresso || (primo"),
    'il lotto non si consuma': (S, "wire        prende = passa", "wire        prende = 1'b0 && passa"),
    'pronti non azzerati all\'avvio': (S, "pronti[i] <= prep_inizio ? 3'd0 : pronti", "pronti[i] <= pronti"),
    'prenotazioni non rese all\'avvio': (S, "occupati[i] <= prep_inizio ? vi_n : occupati", "occupati[i] <= occupati"),
    'copie in viaggio perse all\'avvio': (S, "occupati[i] <= prep_inizio ? vi_n :", "occupati[i] <= prep_inizio ? 3'd0 :"),
    'agenda: due periodi avanti': (S, "avanti != 2'd2", "1'b1"),
    'agenda: non blocca': (S, "avanti == 2'd0 && voce[15:0] == t", "1'b0"),
    'agenda: blocca un ciclo dopo': (S, "avanti == 2'd0 && voce[15:0] == t", "avanti == 2'd0 && voce[15:0] + 1'b1 == t"),
    'fermata non aspettata': (S, "(!ha_fermata || f_v[j[0]])", "1'b1"),
    'fermata senza maschera': (S, "|(ferm_w & maschera)", "|ferm_w"),
    'fermata: posto sbagliato': (S, "f_ferma[j[0]]) || (n_corsa", "f_ferma[~j[0]]) || (n_corsa"),
    'fermata: resta per dopo': (S, "if (chiude) f_v[j[0]] <= 1'b0;", ""),
    'parola della fermata non tenuta': (S, "parola <= f_w[j[0]]", "parola <= f_w[~j[0]]"),
    'un Vcycle in più': (S, "n_corsa + 1 == n_vcycle", "n_corsa == n_vcycle"),
    'j fermo': (S, "if (chiude) j <= j + 1;", ""),
    'apertura prima del tempo': (S, "assign j_ap_su = r_j[DP-1]", "assign j_ap_su = chiude"),
    'scolo: non aspetta la pipeline': (S, "s_cnt <= 16'(NSCOLO)", "s_cnt <= 16'd0"),
    'scolo: non aspetta la raccolta': (S, "racc_vuota && cons_ferma", "cons_ferma"),
    'scolo: non aspetta la consegna': (S, "racc_vuota && cons_ferma", "racc_vuota"),
    'scolo: non aspetta gli stati': (S, "cons_ferma && attesi == 0", "cons_ferma"),
    'conti del credito letti sbagliati': (S, "assign v_n = viaggio[v_l]", "assign v_n = occupati[v_l] + 3'd1"),
    # ------------------------------------------------ raccolta
    'raccolta un ciclo prima': (S, "assign atterra = r_via[D-1]", "assign atterra = r_via[D-2]"),
    'raccolta: `quando` compreso': (R, "atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0]", "atterra ? !atterra_fine && 17'(ta) + 17'd1 >= 17'(q[i].d[15:0]) : ta >= q[i].d[15:0]"),
    'raccolta: non aspetta il periodo': (R, "(rel_n == 0 && (parte ? oltre[1] : oltre[0]))", "rel_n == 0"),
    'raccolta: Vcycle fermo': (R, "if (parte && finale) kw <= kw + 1;", ""),
    'raccolta: il valore non esce': (R, "togli[1][n] <= 1'b1", "togli[1][n] <= 1'b0"),
    'raccolta: ritorno dei valori un ciclo prima': (R, "passo[d] <= passo[d-1]", "passo[d] <= passo[d-1 - 32'(d == 2 * DT)]"),
    'raccolta: vuota con un passo in viaggio': (R, "!in_viaggio && !a_v", "!a_v"),
    'raccolta: reset della riga che manca': (R, "h1_v <= 1'b0; h2_v <= 1'b0; tx_v", "h1_v <= 1'b0; tx_v"),
    'raccolta: fila dei lotti corta': (R, "FB = LB + 2", "FB = LB"),
    'raccolta: riga a 3 bit': (R, "p_riga = pu[29:22]", "p_riga = {5'b0, pu[24:22]}"),
    'raccolta: lotto a 4 bit': (R, "p_lotto = pu[16 +: LB]", "p_lotto = LB'(pu[16 +: 4])"),
    'raccolta: esce sempre': (R, " && pu[45 + 18*i]) togli", ") togli"),
    'raccolta: il valore non esce (gruppi)': (R, "togli[2][n] <= 1'b1", "togli[2][n] <= 1'b0"),          # le due di prima sono nel ramo di DT = 1, queste in quello del circuito vero
    'raccolta: esce sempre (gruppi)': (R, "pu[33 + 18*i] && pu[45 + 18*i] && pu[34 + GB", "pu[33 + 18*i] && pu[34 + GB"),
    'raccolta: parola spostata': (R, "+: 5] == 5'(w) && !p_doppia[i]", "+: 5] == (5'(w) ^ 5'd1) && !p_doppia[i]"),
    'raccolta: riga 0 sempre': (R, "b_ind <= a_inizio + HB'(a_riga)", "b_ind <= a_inizio"),
    'raccolta: una copia sola': (R, "wire a_giro = {1'b0, a_copia} + 3'd1 == q_max", "wire a_giro = 1'b1"),
    'raccolta: copie oltre Q': (R, "+ 3'd1 == q_max", "+ 3'd1 > q_max"),
    'uscita: riga persa se la porta non è pronta': (R, "!tx_v || tx_pronto", "1'b1"),
    'uscita: numero di corsa vivo': (R, "tx_corsa <= h2_corsa", "tx_corsa <= corsa + 16'd1"),
    'uscita: riga non azzerata': (R, "riga <= '0; m_ra <=", "m_ra <="),
    # ------------------------------------------------ consegna
    'consegna: butta la corsa nuova': (K, "butta = decide && !nuova && vecchia", "butta = decide && (nuova || vecchia)"),
    'consegna: prende la corsa nuova': (K, "nuova <= !d_corsa[15] && d_corsa != 0", "nuova <= 1'b0"),
    'consegna: prende la corsa vecchia': (K, "vecchia = passata || stato", "vecchia = stato"),
    'consegna: numero di corsa senza giro': (K, "nuova <= !d_corsa[15] && d_corsa != 0;\n    passata <= d_corsa[15];", "nuova <= sc[47:32] > corsa;\n    passata <= sc[47:32] < corsa;"),
    'consegna: prende da ferma': (K, "|| stato == FERMO ||", "||"),
    'consegna: apre subito': (K, "aperto <= d_k[31] || d_k == 0", "aperto <= 1'b1 || d_k == 0"),
    'consegna: apre lo stato un periodo prima': (K, "(d_k == 1 && s_tipo != T_STATO)", "(d_k == 1)"),
    'consegna: apre gli ingressi un periodo dopo': (K, "|| (d_k == 1 && s_tipo != T_STATO)", ""),
    'consegna: k senza giro': (K, "aperto <= d_k[31] || d_k == 0 ||", "aperto <= sc[31:0] <= j_ap ||"),
    'consegna: copia sbagliata': (K, "c_copia <= sc[0] ^ (s_tipo == T_STATO)", "c_copia <= sc[0]"),
    'consegna: non riguarda chi aspetta (j)': (K, "stato != stato_q || j_ap_su", "stato != stato_q"),
    'consegna: non riguarda chi aspetta (stato, avvio)': (K, "stato != stato_q || j_ap_su", "j_ap_su"),
    'consegna: il posto non si libera': (K, "assign esce = butta || entra", "assign esce = butta"),
    'consegna: un passo in meno': (K, "restano <= (s_passi == 0) ? 16'd1 : s_passi", "restano <= (s_passi <= 1) ? 16'd1 : s_passi - 16'd1"),
    'consegna: posto spostato': (K, "e2_posto[i] <= pu[22 + 28*i +: 11]", "e2_posto[i] <= pu[22 + 28*i +: 11] ^ 11'd1"),
    'consegna: riga 0 sempre': (K, "(e1.ferm || e1.vuoto) ? '0 : HB'(pu[9:0])", "'0"),
    'consegna: fermata del Vcycle sbagliato': (K, "ferm_k0 = ef.copia", "ferm_k0 = ~ef.copia"),
    'consegna: pronto prima di scrivere': (K, "pronto_v = ef.v && ef.ultimo && !ef.ferm", "pronto_v = e1.v && e1.ultimo && !e1.ferm"),
    'consegna: ferma a metà dei passi': (K, "&& !scrive && !entra", ""),
    'consegna: ferma non guarda i registri verso i core': (K, "scrive |= e4[d].v", "scrive |= 1'b0"),
    'consegna: decide coi confronti di prima (j)': (K, "stato != stato_q || j_su_q;", "stato != stato_q;"),
    'consegna: decide coi confronti di prima (j, ingressi)': (K, "j_su_q <= j_ap_su;", "j_su_q <= j_ap_su && s_tipo == T_STATO;"),
    'consegna: decide coi confronti di prima (stato, corsa)': (K, "cambiato = stato != stato_q || j_su_q;", "cambiato = j_su_q;"),
    'consegna: copie oltre Q': (K, "wire w_giro = {1'b0, w_copia[i_l]} + 3'd1 == q_max", "wire w_giro = {1'b0, w_copia[i_l]} + 3'd1 > q_max"),
    'consegna: mai in scolo': (K, "(stato == SCOLO && !di_stato)", "stato == SCOLO"),
    'credito mai reso': (K, "cr_v <= cs_v;", "cr_v <= 1'b0;"),
    'credito non reso per chi è buttato': (K, "{2'b0, butta && sl == LB'(i)} + ", ""),
    'credito reso due volte': (K, "{2'b0, butta && sl == LB'(i)} +", "{2'b0, esce && sl == LB'(i)} +"),
    'credito perso se la porta non è pronta': (K, "if (!cr_v || cr_pronto) begin", "begin"),
    'credito al lotto sbagliato': (K, "cr_lotto <= d_capo[cs_l][23:8]", "cr_lotto <= d_capo[cs_l][23:8] ^ 16'd1"),
    'consegna: riga in arrivo a 3 bit': (K, "HB'(i_riga)] <=", "HB'(i_riga[2:0])] <="),
    'consegna: lotto a 4 bit': (K, "i_l <= rx_lotto[LB-1:0]", "i_l <= LB'(rx_lotto[3:0])"),
    'consegna: lotto senza posti': (K, "!e1.ferm && !e1.vuoto && pu", "!e1.ferm && pu"),
    # ------------------------------------------------ limiti e misure
    'memoria: 6 bit di indirizzo': (C, "mem[m_wa[2 +: RB]][16*q +: 16] <= m_wd", "mem[RB'(m_wa[5:2])][16*q +: 16] <= m_wd"),
    'programma: 10 bit di pc': (C, "h_off[PB-1:0] : pc[PB-1:0]]", "h_off[PB-1:0] : PB'(pc[9:0])]"),
    'NOP a 12 bit': (C, "prossima.w[47:32] : 16'd1", "16'(prossima.w[43:32]) : 16'd1"),
    'memoria: V[a] a 6 bit': (C, "wire  [15:0] ind = {1'b0, s2_base} + v0[15:0]", "wire  [15:0] ind = {1'b0, s2_base} + {10'b0, v0[5:0]}"),
    'N a 6 bit': (S, "(n_corsa + 1 == n_vcycle)", "(6'(n_corsa + 1) == n_vcycle[5:0])"),
    'N a 16 bit': (S, "(n_corsa + 1 == n_vcycle)", "(16'(n_corsa + 1) == n_vcycle[15:0])"),
    'raccolta: 2.048 passi': (R, "pw[i*64 +: 64] <= tr[ia];", "pw[i*64 +: 64] <= tr[RB'(ia[10:0])];"),
    'consegna: 1.024 passi': (K, "pw[i*64 +: 64] <= tc[ip];", "pw[i*64 +: 64] <= tc[RB'(ip[9:0])];"),
    'raccolta: fine del periodo e ultimo passo insieme': (R, "rel_n = rel + (atterra_fine ? 3'sd1 : 3'sd0) - ((parte && finale) ? 3'sd1 : 3'sd0);",
                                                          "rel_n = atterra_fine ? rel + 3'sd1 : rel - ((parte && finale) ? 3'sd1 : 3'sd0);"),
    'raccolta: quando a 12 bit': (R, "atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0]", "atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0]".replace("q[i].d[15:0]", "{4'b0, q[i].d[11:0]}")),
    'host: maschera riletta sbagliata': (M, "5'd8: q_reg <= 64'(maschera);", "5'd8: q_reg <= 64'(vcpl);"),
    'host: ciclo riletto sbagliato': (M, "5'd4: q_reg <= 64'(t);", "5'd4: q_reg <= 64'(vcpl);"),
    'host: ingressi fermi riletti sbagliati': (M, "5'd10: q_reg <= 64'(fermi);", "5'd10: q_reg <= 64'(!fermi);"),
    'agenda: ciclo a 10 bit': (S, "voce[15:0] == t;", "{6'b0, voce[9:0]} == t;"),
    'coda degli XSEND da 256': (C, "xf[x_w[XB-1:0]] <= vu[15:0];", "xf[XB'(x_w[7:0])] <= vu[15:0];"),
    'consegna: primo passo a 8 bit': (K, "ip <= sf[28 +: RB];", "ip <= RB'(sf[28 +: 8]);"),
    'periodo a 12 bit': (S, "t == vcpl - 1'b1", "t[11:0] == vcpl[11:0] - 1'b1"),
    'core senza memoria che dice di averla': (C, "MEM ? 64'(W) : '0", "64'(W)"),
    'NOP oltre la fine del periodo non segnalato': (C, "(av && fine && !fine_testa) || ", ""),
    'reset dei crediti che manca': (S, "if (rst) begin pronti[i] <= '0; occupati[i] <= '0; viaggio[i] <= '0; end", "if (rst) begin pronti[i] <= '0; occupati[i] <= '0; end"),
    'reset dello stato che manca': (S, "stato <= FERMO; j <= '0;", "j <= '0;"),
    'reset della consegna che manca': (K, "if (rst) begin quanti[i] <= '0; ce[i] <= 1'b0; chiuso[i] <= 1'b0; end", "if (rst) chiuso[i] <= 1'b0;"),
    'reset dei crediti da rendere che manca': (K, "deve[i] <= rst ? 3'd0 : deve[i]", "deve[i] <= deve[i]"),
    # ------------------------------------------------ macchina, porta dell'host, errori
    'host: scrive i core in corsa': (M, ".h_v(k_req && !k_attivo)", ".h_v(k_req)"),
    'host: scrive i registri in corsa': (M, "m_req && macch && m_we && !attivo", "m_req && macch && m_we"),
    'host: comando vietato non segnalato': (M, ": 6'b0, cmd_vietato}", ": 6'b0, 1'b0}"),
    'host: lettura in corsa segnalata': (M, "(!macch || m_we)", "1'b1"),
    'host: gli errori si spengono tutti': (M, "? m_wd[7:0] : 8'b0", "? 8'hFF : 8'b0"),
    'host: errore x muto': (M, "e_y, e_x};", "e_y, 1'b0};"),
    'host: errore y muto': (M, "e_arr, e_y, e_x};", "e_arr, 1'b0, e_x};"),
    'host: due arrivi muto': (M, "e_vuota, e_arr, e_y, e_x};", "e_vuota, 1'b0, e_y, e_x};"),
    'host: coda vuota muto': (M, "e_piena, e_vuota, e_arr, e_y", "e_piena, 1'b0, e_arr, e_y"),
    'host: coda piena muto': (M, "{e_secca, e_piena, e_vuota, e_arr", "{e_secca, 1'b0, e_vuota, e_arr"),
    'host: raccolta a vuoto muto': (M, "{e_secca, e_piena, e_vuota, e_arr", "{1'b0, e_piena, e_vuota, e_arr"),
    'host: lotto oltre Q muto': (M, "{e_arrivo, r_rst", "{1'b0, r_rst"),
    'host: errori della prima riga di core muti': (M, "for (int y = 0; y < NY; y++) e_tutti", "for (int y = 1; y < NY; y++) e_tutti"),
    'host: fermo un ciclo prima dei core': (M, "(stato == 2'd0 && attivo) ? 2'd3 : stato", "stato"),
    # ------------------------------------------------ la copia dei segnali di ogni core
    'copie: attivo un ciclo dopo': (M, "k_attivo <= attivo_d;", "k_attivo <= attivo;"),
    'copie: periodo che non finisce': (M, "k_fine <= fine_d;", "k_fine <= 1'b0;"),
    'copie: emissione un ciclo dopo': (S, "assign av_d = !rst && (DP == 1 ? via : r_via[(DP > 1 ? DP : 2) - 2]);", "assign av_d = !rst && r_via[DP - 1];"),
    'copie: Rnd': (M, "k_rnd <= rnd;", "k_rnd <= '0;"),
    'copie: parità di partenza': (M, "k_j0 <= j[0];", "k_j0 <= 1'b0;"),
    'copie: testa caricata un ciclo prima': (S, "16'(NPREP - 3)", "16'(NPREP - 4)"),
    'host: riporto non scritto': (C, "wap = h_off[10:0]; wdp = h_wd[16:0]", "wap = h_off[10:0]; wdp = {1'b0, h_wd[15:0]}"),
    'host: parte della rete non scritta': (C, "wen = h_reg_w && h_alta", "wen = 1'b0"),
    'host: cassetta letta dal posto di dopo': (C, "s1_par} : h_off[CB-1:0]", "s1_par} : h_off[CB-1:0] + 1'b1"),
    'host: cassetta, copie scambiate': (C, "cw_a[CB-1:0] : h_off[CB-1:0]", "cw_a[CB-1:0] : h_off[CB-1:0] ^ 1'b1"),
    'host: j non scritto nell\'apertura': (S, "j <= j_wd; j_ap <= j_wd;", "j <= j_wd;"),
}
# Cambi provati che nessuna prova può vedere, perché non cambiano niente: non sono guasti.
#   zone doppie, `rd` per LST e XSEND e `b` per XSEND: quelle istruzioni non usano il campo, che giri o no;
#   XRCV con la parità `par` al posto di `s1_par`: diverse solo se una XRCV è emessa nell'ultimo ciclo del periodo, e il
#   contratto lo vieta (t + L <= VCPL). `s1_par` servirà con V = 2, dove si può;
#   f_v non azzerato all'avvio: con V = 1 la parola di ogni Vcycle chiuso è già stata tolta, e in scolo le fermate si buttano;
#   agenda confrontata a 10 bit con `t` a 10 bit: si ferma anche altre volte, mai troppo tardi. I valori non cambiano, ci sono più pause.
# prove di ogni guasto, dalla più rapida: circuiti e densi piccoli, poi le dirette
C0, C1, C2, C3 = P.CONF[:4]
PROVE = [(P.caso_circuito, (s, C0), {}) for s in range(20)] + [(P.caso_denso, (s, C0), {}) for s in range(8)]
PROVE += [(P.caso_partenza, (s, C0, j, c), {}) for s, (j, c) in enumerate([(7, 65533), (2 ** 32 - 5, 65535), (2 ** 32 - 1, 7),
          # a fault at the wrap of j shows only if a batch arrives right there: about half of the starts, so several of them
                                                                            (2 ** 32 - 2, 5), (2 ** 32 - 1, 7), (2 ** 32 - 3, 7), (2 ** 32 - 3, 7)])]
PROVE += [(P.caso_attimo_j, (0, C0), {}), (P.caso_attimo_avvio, (0, C0), {}), (P.caso_attimo_ingresso, (0, C0), {})]
PROVE += [(P.caso_ricarica, (s, C0), {}) for s in range(3)] + [(P.caso_comandi, (s, C0), {}) for s in range(2)]
PROVE += [(P.caso_ingressi, (s, C0, s % 4 == 0), {}) for s in range(16)] + [(P.caso_uscite, (s, C0), {}) for s in range(16)]
PROVE += [(P.caso_senza_pause, (s, C0), {}) for s in range(6)] + [(P.caso_corto, (0, C0, q), {}) for q in (1, 2, 5)]
PROVE += [(P.caso_anticipo, (s, C0), {}) for s in range(5)] + [(P.caso_anticipo, (0, P.LENTI), {}), (P.caso_partenza_piena, (0, C0), {}), (P.caso_rifiuti, (0, C0), {})]
PROVE += [(f, a, {}) for f, a in P.LIMITE if f not in (P.limite_memoria, P.limite_indice, P.limite_righe, P.limite_tabelle)]
PROVE += [(P.caso_denso, (s, C1), {}) for s in range(16)] + [(P.caso_ingressi, (s, C1, s % 2 == 0), {}) for s in range(8)]
PROVE += [(P.caso_senza_pause, (s, C1), {}) for s in range(6)] + [(P.caso_corto, (1, C1, q), {}) for q in (1, 2, 3, 5)] + [(P.caso_uscite, (s, C1), {}) for s in range(6)]
PROVE += [(P.caso_errori, (1, C3, q), {}) for q in ('x', 'y', 'arrivi', 'vuota', 'lunga', 'piena', 'secca', 'arrivo')] + [(P.limite_righe, (), {}), (P.limite_tabelle, (), {})]
PROVE += [(P.caso_denso, (s, C2), {}) for s in range(12)] + [(P.limite_memoria, (32768,), {}), (P.limite_indice, (), {}), (P.caso_denso, (0, P.SENZA), {})]
PROVE += [(P.caso_attimo_avvio, (3, P.LONTANI), {})] + [(P.caso_ingressi, (s, C0, False), {}) for s in range(16, 40)]


def sorgente(nome):
    file, a, b = GUASTI[nome]
    with open(os.path.join(QUI, 'rtl', file)) as f:
        s = f.read()
    if s.count(a) != 1:
        raise SystemExit(f'guasto "{nome}": il testo da cambiare c\'è {s.count(a)} volte in {file}')
    return file, s.replace(a, b)


def uno(nome):
    """(nome, prova che lo prende o None, messaggio)"""
    t0, vecchia = time.time(), (rtl4.RTL, rtl4.motore4.CARTELLA)
    with tempfile.TemporaryDirectory(dir=os.environ.get('FNX4_TMP')) as d:
        try:
            if nome:
                rtl4.RTL, rtl4.motore4.CARTELLA = os.path.join(d, 'rtl'), os.path.join(d, 'costruito')
                shutil.copytree(os.path.join(QUI, 'rtl'), rtl4.RTL)
                file, testo = sorgente(nome)
                with open(os.path.join(rtl4.RTL, file), 'w') as f:
                    f.write(testo)
            rtl4._LIB.clear()
            P.VALIDA = nome is None                             # una volta sola: i programmi sono uguali per tutti i guasti
            for f, arg, kw in PROVE:
                try:
                    f(*arg, **kw)
                except (rtl4.DifferenzaRTL, AssertionError) as e:
                    return nome, f'{f.__name__} {arg}', str(e)[:200], time.time() - t0
            return nome, None, '', time.time() - t0
        finally:
            rtl4.RTL, rtl4.motore4.CARTELLA = vecchia


def _figlio(nome, tubo):
    tubo.send(uno(nome))
    tubo.close()


def tutti(nomi, quanti):
    """`uno` per ogni nome, ognuno in un processo suo e `quanti` insieme: se il circuito rotto fa morire il suo (`$fatal`, memoria), si vede e gli altri vanno
    avanti. I processi li apre questo, che non ha altri thread: aperti dai thread di un ThreadPool, ogni tanto uno restava fermo per ore."""
    ctx, attesa, vivi = multiprocessing.get_context('fork'), list(nomi), []
    while attesa or vivi:
        while attesa and len(vivi) < quanti:
            nome = attesa.pop(0)
            di_qua, di_la = ctx.Pipe(duplex=False)
            p = ctx.Process(target=_figlio, args=(nome, di_la))
            p.start()
            di_la.close()
            vivi.append((nome, p, di_qua))
        pronti = multiprocessing.connection.wait([x for _n, p, tubo in vivi for x in (tubo, p.sentinel)])
        for x in [x for x in vivi if x[2] in pronti or x[1].sentinel in pronti]:
            nome, p, tubo = x
            try:
                r = tubo.recv() if tubo.poll(1) else (nome, None, 'IL PROCESSO È MORTO: il guasto va scritto in un altro modo', 0)
            except EOFError:
                r = nome, None, 'IL PROCESSO È MORTO: il guasto va scritto in un altro modo', 0
            p.join()
            tubo.close()
            vivi.remove(x)
            yield r


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--processi', type=int, default=4)
    a.add_argument('--solo', default='')
    a.add_argument('--parte', default='0/1', help='k/n: solo un guasto ogni n, per più macchine insieme')
    a = a.parse_args()
    k, parti = (int(x) for x in a.parte.split('/'))
    nomi = [n for n in GUASTI if a.solo in n][k::parti]
    for n in nomi:
        sorgente(n)
    t0, sfuggiti = time.time(), []
    for n, chi, msg, t in tutti([None] + nomi, a.processi):
        if n is None:
            if chi or msg:
                raise SystemExit(f'senza guasti le prove non passano: {chi}: {msg}')
            print(f'senza guasti: {len(PROVE)} prove passano', flush=True)
        elif chi:
            print(f'preso {n}: {chi}: {msg}  ({t:.0f} s)', flush=True)
        else:
            sfuggiti.append(n)
            print(f'NON PRESO {n} ({t:.0f} s) {msg}', flush=True)
    print(f'{len(nomi) - len(sfuggiti)} guasti presi su {len(nomi)}, {time.time() - t0:.0f} s; non presi: {sfuggiti}')
    sys.exit(bool(sfuggiti))
