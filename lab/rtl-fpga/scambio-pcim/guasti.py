#!/usr/bin/env python3
"""Un guasto alla volta nell'RTL o nella parte host: almeno una prova se ne deve accorgere.
Uso: guasti.py [--processi 4] [numero ...]      scrive risultati/guasti.txt (solo se li fa tutti)
Ogni guasto: una copia dei sorgenti, una riga cambiata (deve esserci una volta sola), il banco ricostruito, le prove finché una fallisce."""
import argparse
import concurrent.futures
import os
import shutil
import subprocess
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
M, R, S, HO = 'rtl/fnxs_manda.sv', 'rtl/fnxs_ricevi.sv', 'rtl/fnxs_scambio.sv', 'host/fnxs_host.h'
G = [
    # chi manda: lotti che escono dalla macchina
    (M, "i_riga != 8'd255 && (dentro", "(dentro", 'un lotto da 256 righe passa'),
    (M, "i_a == l_a && ", "", 'destinazione che cambia a metà lotto'),
    (M, "i_lotto == l_lotto && ", "", 'numero di lotto che cambia a metà'),
    (M, "i_corsa == l_corsa && ", "", 'corsa che cambia a metà'),
    (M, " && i_k == l_k", "", 'k che cambia a metà'),
    (M, ": i_riga == 8'd0);", ": 1'b1);", 'un lotto che non parte dalla riga 0'),
    (M, "end else w <= w0; ", "end ", 'le righe di un lotto buttato restano nel buffer'),
    (M, "        if (i_ultima) w0 <= w + 1'b1;\n", "", 'inizio del lotto non aggiornato'),
    (M, "butta <= !i_ultima && (butta ||", "butta <= !i_ultima && (", 'un lotto sbagliato riprende a metà'),
    (M, "(BB+1)'((1 << BB) - 4)", "(BB+1)'(1 << BB)", 'buffer in uscita senza margine'),
    (M, "(LD+1)'((1 << LD) - 6)", "(LD+1)'(1 << LD)", 'fila dei lotti senza margine'),
    (M, "assign mio_v = i_v && i_mio && !butta && i_giusta;", "assign mio_v = i_v && i_mio;", 'una riga sbagliata per sé stessa passa'),
    (M, "i_mio || (i_p != 4'd9 && attivo[i_p])", "i_mio || i_p != 4'd9", 'righe per un partecipante spento'),
    (M, "c0_p != 4'd9 && attivo[c0_p];", "c0_p != 4'd9;", 'crediti per un partecipante spento'),
    # CRC e testata
    (M, "y2_prima ? 32'hFFFF_FFFF : y3_s", "y3_s", 'CRC che non riparte a ogni lotto'),
    (M, "i_riga + 8'd1, w0[BB-1:0]}", "i_riga, w0[BB-1:0]}", 'una riga in meno nella testata'),
    (M, "z1_s <= t_dati ? t_s : 32'hFFFF_FFFF;", "z1_s <= t_s;", 'CRC dei messaggi di soli crediti'),
    (M, "z3_c <= ~(", "z3_c <= (", 'CRC senza inversione'),
    # crediti
    (M, "cr_n[c0_p] != 5'd16 && ", "", 'un credito in più di 16'),
    (M, "!(prendi && t_p == c0_p)", "1'b1", 'credito che arriva mentre la testata li prende'),
    (M, "(cr_eta[p] >= attesa || cr_n[p] == 5'd16)", "cr_n[p] == 5'd16", 'i crediti soli non partono mai'),
    (M, "5'(g) < cr_n[t_p] ? m[t_p] : 16'd0", "m[t_p]", 'crediti vecchi nei posti liberi della testata'),
    # messaggi e posto
    (M, "t_pieno = t_usati + 24'(t_righe) >", "t_pieno = t_usati >", 'messaggio senza posto nell\'anello'),
    (M, "4'(m_occ) + 4'(z_n) < 4'(1 << LM)", "4'(m_occ) + 4'(z_n) <= 4'(1 << LM)", 'una testata di troppo in fila'),
    (M, "coda[t_p] <= coda[t_p] + 24'(t_righe);", "coda[t_p] <= coda[t_p] + 24'(t_n);", 'posizione che avanza di una riga in meno'),
    # campanelli e indirizzi
    (M, "      if (cadenza == '1) cerca <= 1'b1;\n", "", 'campanelli mai ripetuti'),
    (M, "if (attivo[giro_rip]) begin", "begin", 'campanelli ripetuti anche a chi non c\'è'),
    (M, "(24'd1 << anello_a) >> 2;", "(24'd1 << anello_a) << 1;", '`letto` ridato solo con la ripetizione'),
    (M, "suona[e_p] <= 1'b1;", "", 'messaggio senza campanello subito dopo'),
    (M, "m_awaddr <= e_base | {58'd0, me, 3'd0};", "m_awaddr <= e_base;", 'indirizzo del campanello allineato a 64 byte'),
    (M, "s_camp ? 64'hFF << {me, 3'd0} : '1", "'1", 'il campanello copre quelli degli altri'),
    (M, "wire [6:0]    al_4k = 7'd64 - {1'b0, e_pos[5:0]};", "wire [6:0]    al_4k = 7'd64;", 'raffica di scrittura oltre 4 KB'),
    (M, "+ BB'(e_len) - BB'(e_prima);", "+ BB'(e_len);", 'seconda raffica con le righe spostate'),
    (M, "coda_detta[e_p] <= e_pos + 24'(e_len);", "coda_detta[e_p] <= e_pos + 24'(e_len) + 24'd1;", 'campanello con una riga di troppo'),
    (M, "f_occ < (LF+1)'(1 << LF)", "f_occ < (LF+1)'((1 << LF) + 2)", 'fila delle raffiche che trabocca'),
    (M, "wire           scorre = !m_wvalid || m_wready;", "wire           scorre = 1'b1;", 'W cambia mentre aspetta'),
    (M, "m_wvalid <= s_v; m_wlast <= s_ultima;", "m_wvalid <= s_v; m_wlast <= g_ultima;", 'WLAST fuori posto'),
    (M, "!s_v && !m_wvalid && in_volo == 0;", "!s_v && !m_wvalid;", '`fermo` prima delle conferme'),
    (M, "!m_awvalid && fw == fr && !g_v", "1'b1", '`fermo` con scritture a metà'),
    (M, "e_bresp <= m_bvalid && m_bresp != 2'd0;", "e_bresp <= 1'b0;", 'BRESP ignorato'),
    (M, " && suona == 0 && letto_tanto == 0;", ";", '`niente` con un campanello da suonare'),
    (M, "&& !c0_v && cr_c == 0", "", '`niente` con dei crediti da mandare'),
    (M, "g_v <= fw != fr;", "g_v <= fw != fr && !m_awvalid;", 'il dato aspetta che la shell prenda il suo indirizzo'),
    (M, " && 32'(in_volo) + 32'(m_awvalid) < CONFERME;", ";", 'scritture in volo senza limite'),
    (M, "n_pieno <= !azzera && senza_posto;", "n_pieno <= !azzera && ps == P_DECIDI && t_dati && t_pieno;", 'registro 23: un ciclo su quattro'),
    (M, "            n_campanello <= 1'b1;\n", "", 'registro 19 sempre 0'),
    (M, "cr_eta[p] >= attesa ||", "cr_eta[p] >= 16'd64 ||", 'attesa del registro 7 ignorata'),
    (M, "          turno <= !turno && dw != dr; ", "          turno <= 1'b0; ", 'i crediti soli partono solo quando non ci sono lotti'),
    (M, "if (cadenza == '1) cerca", "if (cadenza[7:0] == '1) cerca", 'campanelli ripetuti ogni 256 cicli e non 512'),
    (M, "(24'd1 << anello_a) >> 2;", "(24'd1 << anello_a) >> 1;", '`letto` ridato a metà anello e non a un quarto'),
    (M, ": hf[g_c[LM-1:0]];", ": hf[hr[LM-1:0]];", 'spenta con dei messaggi in fila: testata di un altro'),
    (M, "giro_cr <= t_p == 4'd8 ? 4'd0 : t_p + 4'd1;", "giro_cr <= 4'd0;", 'i crediti per chi non ha posto fermano gli altri'),
    (M, "!tx_v && !i_v && !dentro &&", "!tx_v && !i_v &&", '`niente` a metà di un lotto'),
    (M, "if (rst) begin m_awvalid <= 1'b0; fw", "if (rst) begin fw", 'un registro del bus senza `rst`'),
    # chi riceve: risposte e controllo
    (R, " && r1_d[31:16] == sessione && ", " && ", 'sessione della testata non controllata'),
    (R, " && r1_d[143:136] <= 8'd16;", ";", 'più di 16 crediti in una testata'),
    (R, "r1_d[63:56] == r1_da", "1'b1", 'mittente non controllato'),
    (R, "r1_d[15:0] == 16'h5846", "1'b1", 'segno non controllato'),
    (R, "r1_d[55:32] == t_pos[r1_t] + 24'(r1_i)", "1'b1", 'posizione non controllata: un messaggio del giro prima è buono'),
    (R, "t_pos[r1_t] + 24'(r1_i)", "t_pos[r1_t]", 'posizione giusta solo per la prima riga di una lettura'),
    (R, "crc_avanti(m_s) == m_u;", "1'b1;", 'CRC non controllato'),
    (R, " || 16'(k_n) + 16'd1 > k_resto;", ";", 'messaggio più lungo del tratto'),
    (R, "t_fatte[q_t] > q_i;", "t_fatte[q_t] >= q_i;", 'riga guardata prima che arrivi'),
    (R, "t_fatte[q_t] > q_i;", "(t_fatte[q_t] > q_i || q_ep != ep_att[q_p]);", 'posto liberato senza aspettare la risposta vecchia'),
    (R, "liberi >= (BB+1)'(c_len);", "liberi != 0;", 'lettura senza posto nel buffer'),
    (R, "&& id_v && liberi", "&& liberi", 'lettura con un ID ancora in volo'),
    (R, "wire           k_vecchio = k_ep != ep_att[k_p];", "wire           k_vecchio = 1'b0;", 'letture della generazione vecchia prese per buone'),
    (R, "req[c_p] <= letto_mio[c_p]; cs", "cs", 'dopo un guasto non si torna indietro'),
    (R, "if (ep_req[c_p] != ep_att[c_p]) cs <= C_SCEGLI; ", "if (1'b0) cs <= C_SCEGLI; ", 'tratto vecchio mai abbandonato'),
    (R, "cf[cw[LC-1:0]] <= {1'b1, pend + 1'b1};", "cf[cw[LC-1:0]] <= {1'b1, pend};", 'una riga buttata non libera il suo posto'),
    (R, "if (v_ultima) begin cf", "if (1'b0) begin cf", 'righe di un messaggio cattivo mai liberate'),
    (R, "dentro <= k_n != 0; verifica <= k_n == 0;", "dentro <= k_n != 0; verifica <= 1'b0;", 'messaggi di soli crediti mai consegnati'),
    (R, "wire [6:0]     al_4k = 7'd64 - {1'b0, c_pos[5:0]};", "wire [6:0]     al_4k = 7'd64;", 'raffica di lettura oltre 4 KB'),
    (R, "wire           cf_posto = (cw - cr) < (LC+1)'((1 << LC) - 2);", "wire           cf_posto = 1'b1;", 'fila verso la consegna che trabocca'),
    # sguardi
    (R, "sg_ora && sg_n != 4'(NSG) &&", "sg_ora &&", 'più di 8 sguardi'),
    (R, "g_dc[i] != 0 && !g_dc[i][23]", "g_dc[i] != 0", '`coda` che torna indietro'),
    (R, "g_dl[i] != 0 && !g_dl[i][23]", "g_dl[i] != 0", '`letto` che torna indietro'),
    (R, " && g_c[i][63:48] == sessione && ", " && ", 'campanello di un\'altra sessione'),
    (R, "if (g_oc[i] <= giro_a) coda", "coda", '`coda` impossibile accettata', "; else e_camp <= 1'b1;\n          end\n          if (g_dl", ";\n          end\n          if (g_dl"),
    (R, "if (g_dl[i] <= g_ol[i]) letto_da", "if (1'b1) letto_da", '`letto` impossibile accettato'),
    (R, "chi = i == io ? 4'd8 : {1'b0, i};", "chi = {1'b0, i};", 'il posto dell\'host letto come il proprio'),
    (R, "sg_conta + 16'd1 >= cadenza", "sg_conta + 16'd1 >= 16'd48", 'cadenza del registro 7 ignorata'),
    (R, " && !(ri_puo && tocca_ri);", ";", 'gli sguardi passano sempre davanti alle righe'),
    (R, "sf[sw[2:0]] <= r1_err ? 512'd0 : r1_d;", "sf[sw[2:0]] <= r1_d;", 'uno sguardo con SLVERR creduto'),
    (R, "!k_ok || k_err ||", "!k_ok ||", 'una testata con SLVERR creduta'),
    (R, "brutto <= brutto || k_err;", "brutto <= brutto;", 'una riga con SLVERR creduta'),
    (R, "giro_c <= c_p == 4'd8 ? 4'd0 : c_p + 4'd1;", "giro_c <= 4'd0;", 'chi legge non gira fra i partecipanti'),
    # consegna
    (R, "x_q[140:136] != 0 && cr_n != 0", "1'b0", 'crediti nuovi sopra quelli non ancora dati'),
    (R, ": o_v && !o_pronto);", ": 1'b0);", '`rx_pronto` ignorato nella consegna'),
    (R, "r <= r + (BB+1)'(d_legge) + ct[BB:0];", "r <= r + ct[BB:0];", 'posto perso fra una consegna e uno scarto'),
    (R, "o_ultima <= h_riga + 8'd1 == h_n;", "o_ultima <= h_riga == h_n;", '`rx_ultima` in ritardo'),
    # errori e fermo
    (R, "if (da_quanto[p] == 2'd2)", "if (da_quanto[p] == 2'd0)", 'errore 6 troppo presto'),
    (R, "if (cade[p]) rilegge[p] <= 1'b1;", "", 'errore 6 mai'),
    (R, "if (avanti[p]) begin rilegge[p] <= 1'b0; ", "if (avanti[p]) begin ", 'errore 6 falso: chi è andato avanti resta segnato'),
    (R, "e_rresp <= !rst && m_rvalid && m_rresp != 2'd0;", "e_rresp <= 1'b0;", 'RRESP ignorato'),
    (R, "!m_arvalid && in_volo == 0;", "1'b1;", '`fermo` con letture in volo'),
    # il modulo
    (S, "attivo[{1'b0, me}] = 1'b0;", "", 'me stesso come un partecipante qualsiasi'),
    (S, "(scrivi && !sempre && acceso) || ", "", 'registri scritti da acceso'),
    (S, " || (accendi && !fermo);", ";", 'accensione prima di `fermo`'),
    (S, "if (accendi) begin errori <= '0; conta <= '0; end", "", 'errori e contatori non azzerati'),
    (S, "assign o_pronto = rx_libero && lw == lr;", "assign o_pronto = rx_libero;", 'una riga persa quando ce n\'è una da sé stessa'),
    (S, ".cred_pronto(!cr_locale)", ".cred_pronto(1'b1)", 'un credito perso quando ce n\'è uno da sé stessa'),
    (S, "wire rx_libero = !rx_v || rx_pronto;", "wire rx_libero = 1'b1;", '`rx_pronto` ignorato in uscita'),
    (S, "(LL+1)'((1 << LL) - 4);", "(LL+1)'(1 << LL);", 'fila verso sé stessa senza margine'),
    (S, "assign cr_pronto = acceso && (cr_mio || m_cr_pronto);", "assign cr_pronto = cr_mio || m_cr_pronto;", 'crediti presi da spento'),
    (S, "if (rst || !acceso) begin rx_v <= 1'b0; cred_v <= 1'b0; end", "if (rst) begin rx_v <= 1'b0; cred_v <= 1'b0; end", 'righe alla macchina da spento'),
    (S, "niente <= acceso && m_niente && lw == lr;", "niente <= acceso && m_niente;", '`niente` con delle righe in fila per sé stessa'),
    # la parte host
    (HO, "h->sessione = (uint16_t)(s >= 0xFFFF ? 1 : s + 1);", "h->sessione = 1; (void)s;", 'sessione sempre 1'),
    (HO, "i < h->tutte; i++) h->p", "i < h->n; i++) h->p", 'le FPGA che questo programma non usa restano accese'),
    (HO, "if (h->tutte < h->n || h->tutte > 8) return -1;", "if (h->tutte > 8) return -1;", '`tutte` dimenticato: dice "ferme" lo stesso'),
    (HO, "while (fnxs_stato(h, i) != FNXS_FERMO && us", "while (i < h->n && fnxs_stato(h, i) != FNXS_FERMO && us", 'una FPGA che non si usa e non si ferma passa per ferma'),
    (HO, "h->p.leggi(h->p.ctx, i, FNXS_R_ID) != FNXS_IDENTITA || ", "", 'identità non controllata'),
    (HO, " || h->p.leggi(h->p.ctx, i, FNXS_R_VERSIONE) != 1", "", 'versione non controllata'),
    (HO, "h->f[i].rendi[h->f[i].rw++ % FNXS_CODA_CREDITI]", "h->f[i].rendi[h->f[i].rw++ % 512]", 'la coda dei crediti dell\'host si sbaglia al giro'),
    (HO, "if (righe > FNXS_MAX_RIGHE) { h->errore |= 4; return -1; }", "", 'l\'host manda più di 255 righe'),
    (HO, "if (((coda - h->f[i].letto) & 0xFFFFFF) <= (1u << h->a)) h->f[i].scritta = coda; else h->errore |= 1;", "h->f[i].scritta = coda;", 'l\'host accetta una `coda` impossibile'),
    (HO, "if (d <= ((h->f[i].coda - h->f[i].letto_da) & 0xFFFFFF)) h->f[i].letto_da = letto; else h->errore |= 1;", "h->f[i].letto_da = letto;", 'l\'host accetta un `letto` impossibile'),
    (HO, "if ((v >> 48) != h->sessione) return;", "", 'l\'host accetta un campanello di un\'altra sessione'),
    (HO, "w0 == (FNXS_SEGNO | (uint32_t)h->sessione << 16) &&", "", 'l\'host non controlla segno e sessione della testata'),
    (HO, " && n <= 16 ", " ", 'l\'host non controlla il numero dei crediti'),
    (HO, " && 1 + righe <= resto", "", 'l\'host prende un messaggio più lungo della coda'),
    (HO, "memset(h->vir[i], 0, fnxs_off_camp(h->a) + 64);", "{}", 'memoria non azzerata prima di riaccendere'),
    (HO, "fnxs_stato(h, i) != FNXS_FERMO && us", "!(fnxs_stato(h, i) & FNXS_FERMO) && us", 'una CL che non risponde passa per ferma'),
    (HO, "if (usati + 1 + righe > giro) return 0;", "if (usati + righe > giro) return 0;", 'l\'host scrive su un posto non letto'),
    (HO, "return d & 0x800000 ? 0 : d;", "return d;", 'l\'host torna indietro con un campanello vecchio'),
    (HO, "if (((h->f[i].letto - h->f[i].detto) & 0xFFFFFF) >= giro / 4) fnxs_suona(h, i);", "", 'l\'host non ridà mai `letto` da solo'),
    (HO, "bene = ~fnxs_crc(c, t, 64) == crc;", "bene = 1;", 'l\'host non controlla il CRC'),
    (HO, "w1 == (pos | (uint32_t)i << 24)", "1", 'l\'host non controlla la posizione'),
    (HO, "  h->p.aspetta_us(h->p.ctx, 1000);\n", "", 'l\'host non aspetta 1 ms'),
    (HO, "  for (int i = 0; i < h->tutte; i++) if (fnxs_stato(h, i) != FNXS_FERMO) return -1;\n", "", 'l\'host riaccende senza spegnere'),
    (HO, "if (h->a < 9 || h->a > 15) return -1;", "", 'l\'host accetta un anello di misura sbagliata'),
    (HO, "if (h->n < 1 || h->tutte < h->n || h->tutte > 8) return -1;", "", 'l\'host accetta un numero di FPGA sbagliato'),
    (HO, "if (fnxs_stato(h, i) != FNXS_ACCESO) return -1;", "", 'una FPGA che non si accende passa per accesa'),
    (HO, "h->p.scrivi(h->p.ctx, i, r + 6, (uint32_t)c_e);", "if (c_e) h->p.scrivi(h->p.ctx, i, r + 6, 1);", 'le FPGA del programma di prima restano partecipanti'),
    (HO, "if (h->f[i].aw - h->f[i].ar + n > FNXS_CODA_CREDITI) { h->errore |= 2; return 0; }", "", 'coda dei crediti avuti che trabocca'),
    (HO, "if (h->f[i].rw - h->f[i].rr >= FNXS_CODA_CREDITI) { h->errore |= 2; return 0; }", "", 'coda dei crediti da rendere che trabocca'),
    (HO, "t[17] = (uint8_t)n;", "t[17] = (uint8_t)(n ? n - 1 : 0);", 'l\'host perde un credito'),
]
# (tipo di costruzione, famiglia, primo seme, quante): dalle più corte
PROVE = [('n', 'dirette', 1, 7), ('n', 'dirette', 9, 12), ('n', 'dirette', 21, 3), ('n', 'dirette', 25, 19), ('n', 'caso', 1, 8), ('n', 'mestesso', 1, 6), ('n', 'rxpronto', 1, 5), ('n', 'ordine', 1, 8),
         ('n', 'spegni', 1, 8), ('n', 'dirette', 8, 1), ('n', 'dirette', 24, 1), ('n', 'pieno', 1, 5), ('n', 'lontane', 1, 6), ('n', 'caso', 100, 25), ('n', 'ordine', 100, 25),
         ('n', 'spegni', 100, 12), ('n', 'rxpronto', 100, 15), ('p', 'caso', 1, 10), ('p', 'dirette', 7, 1)]


def uno(n):
    f, a, b, che = G[n][:4]
    t0, T = time.time(), tempfile.mkdtemp(prefix=f'guasto{n}-')
    try:
        for d in ('rtl', 'host', 'banco'):
            shutil.copytree(os.path.join(QUI, d), os.path.join(T, d), ignore=shutil.ignore_patterns('__pycache__'))
        shutil.copy(os.path.join(QUI, 'costruisci.sh'), T)
        s = open(os.path.join(T, f)).read()
        for x, y in [(a, b)] + ([G[n][4:6]] if len(G[n]) > 4 else []):
            assert s.count(x) == 1, f'guasto {n}: {s.count(x)} volte: {x}'
            s = s.replace(x, y)
        open(os.path.join(T, f), 'w').write(s)
        fatte = set()
        for tipo, fam, s0, q in PROVE:
            if tipo not in fatte:
                r = subprocess.run(['bash', os.path.join(T, 'costruisci.sh'), os.path.join(T, tipo), os.path.join(T, 'rtl'), '000000' if tipo == 'n' else 'FFFE00'],
                                   capture_output=True, text=True, env=dict(os.environ, J='1'))
                if r.returncode:
                    return n, False, 'non si costruisce: ' + r.stdout[-300:], time.time() - t0
                fatte.add(tipo)
            # una corsa per volta: ci si ferma alla prima che fallisce
            for k in range(s0, s0 + q):
                try:
                    r = subprocess.run([os.path.join(T, tipo, 'banco'), fam, str(k), '1'], capture_output=True, text=True, timeout=120)
                except subprocess.TimeoutExpired:
                    return n, True, f'{fam} {k}: non finisce in 120 s', time.time() - t0
                if r.returncode:
                    d = r.stdout.splitlines()
                    return n, True, d[0].replace('MALE ', '') if d else f'{fam} {k}: esce con {r.returncode}', time.time() - t0
        return n, False, 'nessuna prova se ne accorge', time.time() - t0
    finally:
        shutil.rmtree(T, ignore_errors=True)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processi', type=int, default=4)
    p.add_argument('numeri', nargs='*', type=int)
    a = p.parse_args()
    quali = a.numeri or [n for n in range(len(G)) if G[n][3]]
    t0, out = time.time(), {}
    with concurrent.futures.ThreadPoolExecutor(a.processi) as e:
        for n, preso, come, t in e.map(uno, quali):
            out[n] = f'{n:3} {"preso    " if preso else "SCAPPATO "} {G[n][3]} [{G[n][0]}] -> {come[:150]}'
            print(f'{out[n]} ({t:.0f} s)', flush=True)
    presi = sum('preso ' in x for x in out.values())
    fine = f'{presi} guasti presi su {len(out)}'
    print(fine, f'in {time.time() - t0:.0f} s')
    if not a.numeri:
        with open(os.path.join(QUI, 'risultati', 'guasti.txt'), 'w') as f:
            f.write('\n'.join([*out.values(), fine]) + '\n')
    return presi != len(out)


if __name__ == '__main__':
    raise SystemExit(main())
