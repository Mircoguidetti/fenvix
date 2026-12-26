"""One wrong line for every point that was rewritten in the collection and in the delivery: name -> (text of today, wrong text)."""
C = {
    # the queue of the steps read in advance
    'a place more than there are in the queue': ('wire              legge = impegnati < 5 ', 'wire              legge = impegnati < 6 '),
    'only four places used': ('wire              legge = impegnati < 5 ', 'wire              legge = impegnati < 4 '),
    'the last step is not known': ('l1_fin <= ia_fin;', "l1_fin <= 1'b0;"),
    'the table does not start again after the last step': ("ia <= ia_fin ? '0 : ia + 1'b1;", "ia <= ia + 1'b1;"),
    'the read step goes one place too far': ("if (l2_v && nq_dopo == 3'(i))", "if (l2_v && nq == 3'(i))"),
    'the queue does not move on': ("else if (parte && i < 4) q[i] <= q[i + 1];", "else if (parte && i < 1) q[i] <= q[i + 1];"),
    'the steps on the way are not thrown away at the start': ("l1_v <= 1'b0; l2_v <= 1'b0; nq <= '0;", "l2_v <= 1'b0; nq <= '0;"),
    'the queue is not emptied at the start': ("wire              svuota = rst || prep_inizio;", "wire              svuota = rst;"),
    # when a step may start
    'the step behind is never the one looked at': ('(parte ? oltre[1] : oltre[0])', 'oltre[0]'),
    'the cycle that lands now does not count': ('oltre[i] = atterra ? !atterra_fine && ta >= q[i].d[15:0]', 'oltre[i] = atterra ? !atterra_fine && ta > q[i].d[15:0]'),
    'the end of the period counts for the step after': ('atterra ? !atterra_fine && ta >=', 'atterra ? ta >='),
    'periods landed and not collected do not count': ("pronto <= rel_n > 0 || (rel_n == 0 &&", "pronto <= (rel_n >= 0 &&"),
    'the period collected now is not taken away': ("- ((parte && finale) ? 3'sd1 : 3'sd0);", "- 3'sd0;"),
    'a mute program moves the count of the periods': ("if (svuota || n_passi == 0) begin ta", "if (svuota) begin ta"),
    # groups of 16 cores: way out
    'every group takes the value': ("pu[34 + GB + 18*i +: 11 - GB] == (11-GB)'(g);", "1'b1;"),
    'a lane that only looks takes the value too': ("v[i] <= !rst && parte && pu[33 + 18*i] && pu[45 + 18*i]", "v[i] <= !rst && parte && pu[33 + 18*i]"),
    'the groups are not reset': ("v[i] <= !rst && parte &&", "v[i] <= parte &&"),
    'the queues are taken during the reset': ("if (!rst && v[i] && chi[i] == GB'(n))", "if (v[i] && chi[i] == GB'(n))"),
    # groups: way back
    'the core of the step before': ("da[i] <= passo[2*DT-2].corsie", "da[i] <= passo[2*DT-1].corsie"),
    'the group of the step after': ("suo[i] <= passo[2*DT-1].corsie", "suo[i] <= passo[2*DT-2].corsie"),
    'a value of every group': ("scelto[g][i] = suo[i] ? del_gruppo[i] : '0;", "scelto[g][i] = del_gruppo[i];"),
    'a core that is not there gives the value of another one': ("assign vicini[n] = '0; end", "assign vicini[n] = testa[DT-1][0]; end"),
    # the words of the row
    'two lanes on the same word are put together': ("&& p.corsie[18*i + 13 +: 5] == 5'(w) && !p_doppia[i];", "&& p.corsie[18*i + 13 +: 5] == 5'(w);"),
    'of two lanes on the same word the first one stays': ('for (int k = i + 1; k < CN; k++)', 'for (int k = 0; k < i; k++)'),
    'an empty lane writes': ("a_dove[w][i] <= p.corsie[18*i] && ", "a_dove[w][i] <= "),
    'every word of the row is written': ("b_we[w] <= a_dove[w] != 0;", "b_we[w] <= 1'b1;"),
    # copy and first row of the lot, read a cycle before
    'the copy that the step in front is changing is not seen': ("a_copia <= a_cambia ? copia_n :", "a_copia <= 1'b0 ? copia_n :"),
    'the first row that the step in front is changing is not seen': ("a_inizio <= a_cambia ? inizio_n :", "a_inizio <= 1'b0 ? inizio_n :"),
    'the change of another lot is taken': ("a_ultimo && a_lotto == p.lotto;", "a_ultimo;"),
    'a copy more than there are': ("wire a_giro = {1'b0, a_copia} + 3'd1 == q_max;", "wire a_giro = {1'b0, a_copia} == q_max;"),
    'the first copy does not start from the base': ("a_giro ? a_base : a_inizio", "a_giro ? a_inizio : a_inizio"),
    # the lots to send
    'a lot of the queue is lost': ("wire  h1_prende = !h1_v || h2_prende;", "wire  h1_prende = 1'b1;"),
    'the second register changes while the row waits': ("wire  h2_prende = !h2_v || (scorre && ultima_r);", "wire  h2_prende = !h2_v || ultima_r;"),
    'the last row is found one later': ("ultima_r <= riga + 8'd2 == h2_righe;", "ultima_r <= riga + 8'd1 == h2_righe;"),
    'a lot of one row is not seen': ("ultima_r <= h1_righe == 8'd1;", "ultima_r <= 1'b0;"),
    'the rows do not go on in the memory': ("m_ra <= m_ra + 1'b1;", "m_ra <= m_ra;"),
    # sizes: only programs as large as the real ones see these
    'the table has 64 steps': ("pw[i*64 +: 64] <= tr[ia];", "pw[i*64 +: 64] <= tr[RB'(ia[5:0])];"),
    'the cycle of a step has 8 bits': ("atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0]", "atterra ? !atterra_fine && ta >= {8'd0, q[i].d[7:0]} : ta > {8'd0, q[i].d[7:0]}"),
    'the queue of the lots to send has 32 places': ("localparam int FB = LB + 2;", "localparam int FB = LB - 1;"),
    'the last row has 3 bits': ("ultima_r <= riga + 8'd2 == h2_righe;", "ultima_r <= 3'(riga + 8'd2) == h2_righe[2:0];"),
    'the rows of a copy have 3 bits': ("a_inizio + HB'(a_righe);", "a_inizio + HB'(a_righe[2:0]);"),
    'the lots waiting are not thrown away by the reset': ("fr <= '0; h1_v <= 1'b0; h2_v <= 1'b0; tx_v <= 1'b0;", "fr <= '0; tx_v <= 1'b0;"),
}
D = {
    'the credits do not go around': ("cl_dopo <= rst ? oltre('0) : oltre(cs_l);", "cl_dopo <= '0;"),
    # sizes that only large programs reach
    'size: rows of a copy, 3 bits': ("x_base + HB'(sf[27:18]);", "x_base + HB'(sf[20:18]);"),
    'size: rows of a copy, 7 bits': ("x_base + HB'(sf[27:18]);", "x_base + HB'(sf[24:18]);"),
    'size: first row, 8 bits': ("x_base <= r_base[sl];", "x_base <= HB'(r_base[sl][7:0]);"),
    'size: steps of a lot, 3 bits': ("s_passi = sf[59:44];", "s_passi = 16'(sf[46:44]);"),
    'size: steps of a lot, 11 bits': ("s_passi = sf[59:44];", "s_passi = 16'(sf[54:44]);"),
    'size: first step, 6 bits': ("ip <= sf[28 +: RB];", "ip <= RB'(sf[28 +: 6]);"),
    'size: the turn of the credits stops at lot 48': ("oltre[i] = i > 32'(ultimo);", "oltre[i] = i > 32'(ultimo) && i < 48;"),
    # place of the lot, read before
    'a place more than there are': ("wire r_giro = {1'b0, x_copia} + 3'd1 == q_max;", "wire r_giro = {1'b0, x_copia} == q_max;"),
    'the place does not go on': ("n_copia <= r_giro ? 2'd0 : x_copia + 2'd1;", "n_copia <= r_giro ? 2'd0 : x_copia;"),
    'the first row does not go on': ("x_base + HB'(sf[27:18]);", "x_base;"),
    'the first place does not start from the base': ("n_base <= r_giro ? sf[2 +: HB]", "n_base <= r_giro ? x_base"),
    # which lots there are
    'a lot that arrives is not seen': ("ce[i] <= (su && !giu) || (", "ce[i] <= ("),
    'a lot that left is still seen': ("!(giu && !su && quanti[i] == 3'd1))", "1'b1)"),
    'the lots are not forgotten by the reset': ("quanti[i] <= '0; ce[i] <= 1'b0;", "ce[i] <= 1'b0;"),
    'the turn starts always from the first lot': ("wire [LB:0] cand = scegli(ce & ~chiuso, sl_dopo);", "wire [LB:0] cand = scegli(ce & ~chiuso, '0);"),
    'the lot just served comes first again': ("oltre[i] = i > 32'(ultimo);", "oltre[i] = i >= 32'(ultimo);"),
    # words
    'two lanes for the same core are put together': ("e3_cv <= rst ? '0 : e2_cv & ~e2_doppia;", "e3_cv <= rst ? '0 : e2_cv;"),
    'of two lanes for the same core the first one stays': ('for (int k = i + 1; k < CN; k++)', 'for (int k = 0; k < i; k++)'),
    'an empty lane counts as double': ("if (e2_cv[k] && e2_core[k] == e2_core[i])", "if (e2_core[k] == e2_core[i])"),
    'the cassettes are still being written and it says it is still': ("for (int d = 1; d <= DT; d++) scrive |= e4[d].v;", "for (int d = 1; d < DT; d++) scrive |= e4[d].v;"),
    # reset
    'the words of the first register are not reset': ("e2_cv[i] <= !rst && e1.v", "e2_cv[i] <= e1.v"),
    'the words of the second register are not reset': ("e3_cv <= rst ? '0 : e2_cv", "e3_cv <= e2_cv"),
    'the words of the groups are not reset': ("v[i] <= !rst && e3_cv[i] &&", "v[i] <= e3_cv[i] &&"),
    'the words of the cores are not reset': ("cv[2][n] <= !rst && qui_v;", "cv[2][n] <= qui_v;"),
    # groups of 16 cores
    'every group writes the word': ("e3_cv[i] && e3_core[i][10:GB] == (11-GB)'(g);", "e3_cv[i];"),
    # (e2.copia in place of e3.copia changes nothing: between the steps of two lots there are at least 4 cycles)
    'the copy is the other one': ("dove[i] <= {e3_posto[i], e3.copia};", "dove[i] <= {e3_posto[i], !e3.copia};"),
    'the word goes to the neighbour too': ("if (v[i] && chi[i] == GB'(n))", "if (v[i] && chi[i][GB-1:1] == 3'(n >> 1))"),
    # credits
    'a credit is given twice': ("else if (cr_prende) cs_v <= 1'b0;", "else if (cr_prende && cs_l[0]) cs_v <= 1'b0;"),
    'the credit chosen changes while it waits': ("if (!cs_v) begin", "if (1'b1) begin"),
    'the count of the credits goes down while it waits': ("wire             cr_prende = cs_v && (!cr_v || cr_pronto);", "wire             cr_prende = cs_v;"),
    'the credits are not forgotten by the reset': ("deve[i] <= rst ? 3'd0 : deve[i]", "deve[i] <= deve[i]"),
    'the credit chosen is not forgotten by the reset': ("begin cr_v <= 1'b0; cs_v <= 1'b0;", "begin cr_v <= 1'b0;"),
}
B = {
    # the lanes of the beat
    'a lane with some bytes counts as whole': ("p_piena <= p_piena >> 1;", "p_piena <= {p_piena[0], p_piena[7:1]} | ~p_vuota >> 1;"),
    'the lanes do not move on': ("p_piena <= p_piena >> 1;", ""),
    'an empty lane is an error': ("p_vuota <= p_vuota >> 1;", ""),
    'a lane goes to the port over the window': ("wire        w_corsia_va = p_dentro && p_piena[0];", "wire        w_corsia_va = !p_cattivo && p_piena[0];"),
    'a lane goes to the port in a wrong burst': ("wire        w_corsia_va = p_dentro && p_piena[0];", "wire        w_corsia_va = !p_fuori && p_piena[0];"),
    # the address
    'the row after is the same row': ("p_riga_dopo <= p_riga + 1;", "p_riga_dopo <= p_riga;"),
    'the end of the window is not seen between two beats': ("p_fuori_dopo <= p_riga_dopo[57:29] != 0;", "p_fuori_dopo <= p_fuori;"),
    'the end of the window is seen one row early': ("p_fuori_dopo <= p_riga_dopo[57:29] != 0;", "p_fuori_dopo <= p_riga_dopo[57:29] != 0 || &p_riga_dopo[28:0];"),
    'a write over the window is not seen': ("p_fuori <= pcis_awaddr[63:35] != 0;", "p_fuori <= pcis_awaddr[62:35] != 0;"),
    'a write over the window goes to the port': ("pcis_awsize != SIZE64 || pcis_awaddr[63:35] != 0);", "pcis_awsize != SIZE64 || pcis_awaddr[63:36] != 0);"),
    'a read over the window is not an error': ("p_fuori <= pcis_araddr[63:35] != 0;", "p_fuori <= 1'b0;"),
    'a read over the window goes to the port': ("pcis_arsize != SIZE64 || pcis_araddr[63:35] != 0);", "pcis_arsize != SIZE64);"),
    'a write that is not INCR goes to the port': ("p_dentro <= !(pcis_awburst != INCR ||", "p_dentro <= !("),
    # the beat after, taken without a pause
    'the beat after waits for one more cycle': ("p_finisce <= p_corsia == 3'd6 && !p_ultima;", "p_finisce <= 1'b0;"),
    'after the last beat another one is taken': ("p_finisce <= p_corsia == 3'd6 && !p_ultima;", "p_finisce <= p_corsia == 3'd6;"),
    'the beat after is taken while the OCL has the port': ("(p_finisce && !(p_dentro && p_piena[0] && o_req));", "p_finisce;"),
    'the beat after always waits for the OCL': ("(p_finisce && !(p_dentro && p_piena[0] && o_req));", "(p_finisce && !o_req);"),
    # errors
    'a lane with some bytes is not an error': ("p_dentro && !p_piena[0] && !p_vuota[0]) err_set[0]", "1'b0) err_set[0]"),
    'a lane over the window is an error also if empty': ("!p_cattivo && p_fuori && !p_vuota[0]) err_set[1]", "!p_cattivo && p_fuori) err_set[1]"),
    # OCL
    'an address with a bit too many is a register of the machine': ("aw_macch <= e_macch(ocl_awaddr);", "aw_macch <= ocl_awaddr[6];"),
    'a read with a bit too many is a register of the machine': ("ar_macch <= e_macch(ocl_araddr);", "ar_macch <= ocl_araddr[6];"),
    'an address with a bit too many is a register of the bridge': ("aw_a <= basso(ocl_awaddr);", "aw_a <= ocl_awaddr[5:0];"),
    'a read with a bit too many is a register of the bridge': ("ar_a <= basso(ocl_araddr);", "ar_a <= ocl_araddr[5:0];"),
    'a register of the machine turns the errors off': ("!aw_macch && aw_a == OCL_ERRORI[5:0])", "aw_a == OCL_ERRORI[5:0])"),
    'a register of the machine resets the cores': ("!aw_macch && aw_a == OCL_RST_CORE[5:0] &&", "aw_a == OCL_RST_CORE[5:0] &&"),
    'a register of the machine is a command': ("(!aw_macch && aw_a == OCL_IND_CMD[5:0] &&", "(aw_a == OCL_IND_CMD[5:0] &&"),
}
FAULTS = {'collection': C, 'delivery': D, 'bridge': B}
