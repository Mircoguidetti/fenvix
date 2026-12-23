// Scambio fra FPGA, chi riceve: campanelli e messaggi dalla memoria dell'host (AR, R) -> righe e crediti per la macchina.
// Contratto: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Partecipanti: 0-7 le FPGA, 8 l'host.
//
//   sguardi (ID 24-31) -> coda e letto di ogni partecipante -> CHIEDI: un partecipante alla volta, tutto il tratto (ID 0-23)
//   risposte, in qualunque ordine -> buffer (il posto è già riservato) e riassunto di ogni riga
//   CONTROLLA: scorre i posti nell'ordine in cui sono stati riservati; buono -> CONSEGNA; se no quel partecipante si rilegge
//
// Un posto si libera solo dopo che il controllo ci è passato, cioè dopo che la sua risposta è arrivata, anche se la riga è da buttare:
// se no una risposta in ritardo coprirebbe righe nuove già controllate.
module fnxs_ricevi #(
  parameter int BB = 9,                    // log2 delle righe del buffer
  parameter int NID = 24,                  // letture di righe in volo al più; gli ID dopo sono degli sguardi
  parameter int BS = 18,                   // l'errore 6 si accende dopo 2-3 volte 2^BS cicli
  parameter logic [23:0] POS0 = '0
) (
  input  logic         clk, rst, acceso,
  output logic         quieto,
  // configurazione, ferma da acceso
  input  logic [2:0]   me,
  input  logic [3:0]   anello_a,
  input  logic [15:0]  sessione,
  input  logic [8:0]   attivo,             // senza me stesso
  input  logic [15:0]  cadenza,            // cicli fra due sguardi
  input  logic [63:0]  camp_mio,
  input  logic [8:0][63:0] anello,
  // da e verso chi manda
  output logic [8:0][23:0] letto_da,       // p ha letto, dal mio anello verso di lui, fino a qui
  input  logic [8:0][23:0] coda_da,        // fin dove ho scritto per p
  output logic [8:0][23:0] letto_mio,      // ho letto, dall'anello di p, fino a qui
  // verso la macchina
  output logic         o_v, input logic o_pronto,
  output logic [15:0]  o_lotto, o_corsa,
  output logic [31:0]  o_k,
  output logic [7:0]   o_riga,
  output logic         o_ultima,
  output logic [511:0] o_d,
  output logic         cred_v, input logic cred_pronto,
  output logic [15:0]  cred_lotto,
  // eventi: errori e contatori
  output logic         e_rresp, e_camp, e_fermo,
  output logic         n_messaggio, n_riga, n_rilettura,
  // AXI4, canali di lettura
  output logic         m_arvalid, input logic m_arready,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [4:0] m_arid,
  input  logic         m_rvalid, input logic [4:0] m_rid, input logic [511:0] m_rdata, input logic [1:0] m_rresp,
  input  logic         m_rlast
);
  `include "fnxs_crc.svh"
  localparam int NSG = 8;

  logic azzera;
  assign azzera = rst || !acceso;

  function automatic logic [3:0] a_giro(input logic [8:0] v, input logic [3:0] da);
    a_giro = 4'd0;
    for (int i = 8; i >= 0; i--) if (v[i]) a_giro = 4'(i);
    for (int i = 8; i >= 0; i--) if (v[i] && 4'(i) >= da) a_giro = 4'(i);
  endfunction

  // ================================================================ risposte: un registro, poi buffer e riassunto
  logic         r1_v, r1_sg, r1_err;
  logic [4:0]   r1_t;
  logic [511:0] r1_d;
  always_ff @(posedge clk) begin
    r1_v <= m_rvalid && !azzera; r1_sg <= m_rid >= 5'(NID); r1_t <= m_rid; r1_d <= m_rdata; r1_err <= m_rresp != 2'd0;
    e_rresp <= !rst && m_rvalid && m_rresp != 2'd0;
  end
  // di ogni lettura in volo: primo posto nel buffer, posizione, da chi; righe arrivate
  logic [NID-1:0]         occupato;
  logic [NID-1:0][BB-1:0] t_base;
  logic [NID-1:0][23:0]   t_pos;
  logic [NID-1:0][3:0]    t_p;
  logic [NID-1:0][6:0]    t_arr, t_fatte;  // arrivate; arrivate e con il riassunto scritto

  localparam int BR = 8 + 1 + 1 + 32 + 32; // {righe, testata giusta, errore, crc scritto, crc della riga}
  logic         r2_v, r3_v, r4_v, r2_err, r3_err;
  logic [4:0]   r2_t, r3_t, r4_t;
  logic [BB-1:0] r2_a, r3_a;
  logic [255:0] r2_p;
  logic [31:0]  r2_c, r3_c, r3_b;
  logic [7:0]   r2_n, r3_n;
  logic         r2_ok, r3_ok;
  wire          riga_v = r1_v && !r1_sg;
  wire [6:0]    r1_i = t_arr[r1_t];
  wire [BB-1:0] r1_a = t_base[r1_t] + BB'(r1_i);
  wire [7:0]    r1_da = t_p[r1_t] == 4'd8 ? 8'd255 : {4'd0, t_p[r1_t]};
  logic [511:0] buf_m [0:(1<<BB)-1];
  logic [BR-1:0] ria_m [0:(1<<BB)-1];
  always_ff @(posedge clk) begin
    if (riga_v) buf_m[r1_a] <= r1_d;
    r2_v <= riga_v && !azzera; r2_t <= r1_t; r2_a <= r1_a; r2_err <= r1_err; r2_p <= crc_pezzi(r1_d);
    r2_c <= r1_d[191:160]; r2_n <= r1_d[135:128];
    r2_ok <= r1_d[15:0] == 16'h5846 && r1_d[31:16] == sessione && r1_d[55:32] == t_pos[r1_t] + 24'(r1_i)
             && r1_d[63:56] == r1_da && r1_d[143:136] <= 8'd16;
    r3_v <= r2_v && !azzera; r3_t <= r2_t; r3_a <= r2_a; r3_err <= r2_err; r3_b <= crc_unisci(r2_p); r3_c <= r2_c; r3_n <= r2_n;
    r3_ok <= r2_ok;
    if (r3_v) ria_m[r3_a] <= {r3_n, r3_ok, r3_err, r3_c, r3_b};
    r4_v <= r3_v && !azzera; r4_t <= r3_t;
  end

  // ================================================================ sguardi ai campanelli
  logic [NSG-1:0] sg_occ;                  // ID degli sguardi in volo
  logic [3:0]     sg_n;                    // sguardi in volo o ancora da guardare
  logic [15:0]    sg_conta;
  logic           sg_ora;
  logic [511:0]   sf [0:NSG-1];
  logic [3:0]     sw, sr;
  logic [2:0]     sg_id;
  always_comb begin
    sg_id = 3'd0;
    for (int i = NSG-1; i >= 0; i--) if (!sg_occ[i]) sg_id = 3'(i);
  end
  wire sg_arriva = r1_v && r1_sg;
  always_ff @(posedge clk) begin
    if (sg_arriva) sf[sw[2:0]] <= r1_err ? 512'd0 : r1_d;      // sessione 0 con un errore: non vale (vedi sotto)
    if (azzera) sw <= '0; else if (sg_arriva) sw <= sw + 4'd1;
  end
  // un campanello alla volta in tre passi: così il confronto vede sempre l'ultimo valore accettato
  logic [1:0]       gs;
  logic [7:0][63:0] g_c;
  logic [7:0]       g_val;
  logic [7:0][23:0] g_dc, g_dl, g_oc, g_ol;
  logic [8:0][23:0] coda;                  // p ha scritto, nel suo anello verso di me, fino a qui
  function automatic logic [3:0] chi(input logic [2:0] i, input logic [2:0] io);
    chi = i == io ? 4'd8 : {1'b0, i};      // il mio posto è dell'host
  endfunction
  wire [23:0] giro_a = 24'd1 << anello_a;
  always_ff @(posedge clk) begin
    e_camp <= 1'b0;
    if (azzera) begin
      gs <= 2'd0; sr <= '0;
      for (int p = 0; p < 9; p++) begin coda[p] <= POS0; letto_da[p] <= POS0; end
    end else case (gs)
      2'd0: if (sw != sr) begin g_c <= sf[sr[2:0]]; sr <= sr + 4'd1; gs <= 2'd1; end
      2'd1: begin
        for (int i = 0; i < 8; i++) begin
          g_val[i] <= attivo[chi(3'(i), me)] && g_c[i][63:48] == sessione && g_c[i] != 64'd0;
          g_dc[i] <= g_c[i][23:0] - coda[chi(3'(i), me)];          // quanto va avanti
          g_dl[i] <= g_c[i][47:24] - letto_da[chi(3'(i), me)];
          g_oc[i] <= g_c[i][23:0] - letto_mio[chi(3'(i), me)];     // righe da leggere: al più un anello
          g_ol[i] <= coda_da[chi(3'(i), me)] - letto_da[chi(3'(i), me)];  // righe che p può ancora leggere
        end
        gs <= 2'd2;
      end
      default: begin
        for (int i = 0; i < 8; i++) if (g_val[i]) begin
          if (g_dc[i] != 0 && !g_dc[i][23]) begin
            if (g_oc[i] <= giro_a) coda[chi(3'(i), me)] <= g_c[i][23:0]; else e_camp <= 1'b1;
          end
          if (g_dl[i] != 0 && !g_dl[i][23]) begin
            if (g_dl[i] <= g_ol[i]) letto_da[chi(3'(i), me)] <= g_c[i][47:24]; else e_camp <= 1'b1;
          end
        end
        gs <= 2'd0;
      end
    endcase
  end

  // ================================================================ CHIEDI: gli indirizzi
  typedef enum logic [1:0] {C_SCEGLI, C_APRI, C_TRATTO, C_EMETTI} c_stato_t;
  c_stato_t      cs;
  logic [8:0]    ep_att, ep_req;           // generazione: `ep_att` cambia quando un messaggio non va bene, `ep_req` lo raggiunge
  logic [8:0]    vuole;
  logic [8:0][23:0] req;                   // la prossima riga da chiedere
  logic [3:0]    c_p, giro_c;
  logic [23:0]   c_pos;
  logic [15:0]   c_resto;                  // righe del tratto ancora da chiedere: il tratto finisce alla fine di un messaggio
  logic [63:0]   c_base;
  logic [6:0]    c_len;
  logic [BB:0]   w, r;                     // posti riservati, posti liberati
  wire [BB:0]    liberi = (BB+1)'(1 << BB) - (w - r);
  logic          id_v;
  logic [4:0]    id;
  localparam int LQ = 5;
  localparam int BQ = 4 + 1 + 5 + 7 + 16;  // {da chi, generazione, ID, righe, resto del tratto}
  logic [BQ-1:0] qf [0:(1<<LQ)-1];         // le letture nell'ordine dei posti: al più NID
  logic [LQ:0]   qw, qr;
  wire           ar_ok = !m_arvalid || m_arready;
  logic          tocca_ri;                 // dopo uno sguardo tocca alle righe, se ce ne sono: una shell che regge poche letture non le ferma
  wire           ri_puo = cs == C_EMETTI && ep_req[c_p] == ep_att[c_p] && id_v && liberi >= (BB+1)'(c_len);
  wire           sg_via = !azzera && ar_ok && sg_ora && sg_n != 4'(NSG) && !(ri_puo && tocca_ri);     // con sg_n < 8 un ID è libero
  wire           ri_via = !azzera && ar_ok && !sg_via && ri_puo;
  wire [6:0]     al_4k = 7'd64 - {1'b0, c_pos[5:0]};
  logic          libera_v;                 // CONTROLLA ha finito con questo ID
  logic [4:0]    libera_t;
  logic [5:0]    in_volo;
  always_ff @(posedge clk) begin
    if (rst) begin m_arvalid <= 1'b0; in_volo <= '0; end
    else begin
      if (m_arready) m_arvalid <= 1'b0;
      in_volo <= in_volo + 6'(sg_via || ri_via) - 6'(m_rvalid && m_rlast);
      if (sg_via) begin m_arvalid <= 1'b1; m_araddr <= camp_mio; m_arlen <= 8'd0; m_arid <= 5'(NID) + 5'(sg_id); end
      if (ri_via) begin
        m_arvalid <= 1'b1; m_arlen <= {1'b0, c_len} - 8'd1; m_arid <= id;
        m_araddr <= c_base | {34'd0, c_pos & (giro_a - 24'd1), 6'd0};
      end
    end
    if (azzera || ri_via) tocca_ri <= 1'b0; else if (sg_via) tocca_ri <= 1'b1;
    // sguardi
    if (azzera) begin sg_occ <= '0; sg_n <= '0; sg_conta <= '0; sg_ora <= 1'b1; end
    else begin
      if (sg_conta + 16'd1 >= cadenza) begin sg_conta <= '0; sg_ora <= 1'b1; end
      else begin sg_conta <= sg_conta + 16'd1; if (sg_via) sg_ora <= 1'b0; end
      if (sg_via) sg_occ[sg_id] <= 1'b1;
      if (sg_arriva) sg_occ[r1_t[2:0]] <= 1'b0;
      sg_n <= sg_n + 4'(sg_via) - 4'(gs == 2'd0 && sw != sr);
    end
    // righe
    id_v <= 1'b0;
    for (int i = NID-1; i >= 0; i--) if (!occupato[i]) begin id <= 5'(i); id_v <= 1'b1; end
    for (int p = 0; p < 9; p++) vuole[p] <= attivo[p] && (ep_req[p] != ep_att[p] || req[p] != coda[p]);
    if (azzera) begin
      cs <= C_SCEGLI; vuole <= '0; giro_c <= '0; w <= '0; qw <= '0; occupato <= '0; ep_req <= '0; id_v <= 1'b0;
      for (int p = 0; p < 9; p++) req[p] <= POS0;
      t_arr <= '0; t_fatte <= '0;
    end else begin
      if (riga_v) t_arr[r1_t] <= t_arr[r1_t] + 7'd1;
      if (r4_v) t_fatte[r4_t] <= t_fatte[r4_t] + 7'd1;
      if (libera_v) occupato[libera_t] <= 1'b0;
      case (cs)
        C_SCEGLI: if (vuole != 0) begin c_p <= a_giro(vuole, giro_c); cs <= C_APRI; end
        C_APRI: begin
          giro_c <= c_p == 4'd8 ? 4'd0 : c_p + 4'd1;
          c_base <= anello[c_p]; c_pos <= req[c_p]; c_resto <= 16'(coda[c_p] - req[c_p]);
          cs <= C_TRATTO;
          if (ep_req[c_p] != ep_att[c_p]) begin                 // si ricomincia dal messaggio che non andava
            ep_req[c_p] <= ep_att[c_p]; req[c_p] <= letto_mio[c_p]; cs <= C_APRI; giro_c <= giro_c;
          end
        end
        C_TRATTO: begin
          c_len <= c_resto > 16'(al_4k) ? al_4k : c_resto[6:0];
          cs <= c_resto == 0 ? C_SCEGLI : C_EMETTI;
        end
        default:
          if (ep_req[c_p] != ep_att[c_p]) cs <= C_SCEGLI;       // il resto del tratto si butterebbe
          else if (ri_via) begin
            occupato[id] <= 1'b1; t_base[id] <= w[BB-1:0]; t_pos[id] <= c_pos; t_p[id] <= c_p; t_arr[id] <= '0; t_fatte[id] <= '0;
            qf[qw[LQ-1:0]] <= {c_p, ep_req[c_p], id, c_len, c_resto}; qw <= qw + 1'b1;
            w <= w + (BB+1)'(c_len);
            c_pos <= c_pos + 24'(c_len); req[c_p] <= c_pos + 24'(c_len); c_resto <= c_resto - 16'(c_len);
            cs <= C_TRATTO;
          end
      endcase
    end
  end

  // ================================================================ CONTROLLA
  // lettura dei riassunti, una riga per ciclo, appena ci sono
  logic          q_v;
  logic [3:0]    q_p;
  logic          q_ep;
  logic [4:0]    q_t;
  logic [6:0]    q_len, q_i;
  logic [15:0]   q_resto;
  logic [BB-1:0] q_a;
  logic          k_en;                     // il controllo può prendere una riga
  wire           q_c = q_v && k_en && t_fatte[q_t] > q_i;
  wire           q_ultima = q_i + 7'd1 == q_len;
  logic          k_v, k_ep, k_ultima;
  logic [3:0]    k_p;
  logic [15:0]   k_resto;                  // righe del tratto da questa in poi
  logic [BR-1:0] k_q;
  always_ff @(posedge clk) begin
    libera_v <= !azzera && q_c && q_ultima; libera_t <= q_t;
    if (k_en) begin
      k_v <= q_c; k_ep <= q_ep; k_p <= q_p; k_ultima <= q_ultima; k_resto <= q_resto;
      k_q <= ria_m[q_a];
    end
    if (q_c) begin q_i <= q_i + 7'd1; q_a <= q_a + 1'b1; q_resto <= q_resto - 16'd1; end
    if (!q_v || (q_c && q_ultima)) begin
      q_v <= qw != qr;
      {q_p, q_ep, q_t, q_len, q_resto} <= qf[qr[LQ-1:0]]; q_i <= '0;
      if (qw != qr) qr <= qr + 1'b1;
    end
    if (azzera) begin q_v <= 1'b0; qr <= '0; q_a <= '0; k_v <= 1'b0; end
  end

  wire [7:0]  k_n = k_q[73:66];
  wire        k_ok = k_q[65], k_err = k_q[64];
  wire [31:0] k_c = k_q[63:32], k_b = k_q[31:0];
  logic       dentro, brutto, verifica;    // a metà di un messaggio; ha una riga con errore; tutte le righe viste: torna il CRC?
  logic       v_ultima;                    // l'ultima riga del messaggio è anche l'ultima della lettura
  logic [3:0] v_p;
  logic [7:0] m_n, m_resto;
  logic [31:0] m_s, m_u;                   // registro del CRC; quanto deve valere dopo un altro passo
  logic [BB:0] pend;                       // righe guardate e non ancora passate a CONSEGNA
  localparam int LC = 4;
  logic [BB+1:0] cf [0:(1<<LC)-1];         // {da buttare, righe}
  logic [LC:0]   cw, cr;
  wire           cf_posto = (cw - cr) < (LC+1)'((1 << LC) - 2);
  wire           v_buono = !brutto && crc_avanti(m_s) == m_u;
  wire           k_vecchio = k_ep != ep_att[k_p];
  wire           k_testa_no = !k_ok || k_err || 16'(k_n) + 16'd1 > k_resto;
  assign k_en = !verifica && cf_posto;
  logic [8:0]    avanti, cade;             // il partecipante ha un messaggio buono; uno da rileggere
  always_ff @(posedge clk) begin
    n_messaggio <= 1'b0; n_rilettura <= 1'b0; avanti <= '0; cade <= '0;
    if (azzera) begin
      dentro <= 1'b0; verifica <= 1'b0; pend <= '0; cw <= '0; ep_att <= '0;
      for (int p = 0; p < 9; p++) letto_mio[p] <= POS0;
    end else if (verifica) begin
      verifica <= 1'b0;
      if (v_buono) begin
        cf[cw[LC-1:0]] <= {1'b0, pend}; cw <= cw + 1'b1; pend <= '0;
        letto_mio[v_p] <= letto_mio[v_p] + 24'(m_n) + 24'd1;
        n_messaggio <= 1'b1; avanti[v_p] <= 1'b1;
      end else begin
        ep_att[v_p] <= !ep_att[v_p]; n_rilettura <= 1'b1; cade[v_p] <= 1'b1;
        if (v_ultima) begin cf[cw[LC-1:0]] <= {1'b1, pend}; cw <= cw + 1'b1; pend <= '0; end
      end
    end else if (k_v && k_en) begin
      pend <= pend + 1'b1;
      v_p <= k_p; v_ultima <= k_ultima;
      if (!k_vecchio && dentro) begin
        m_s <= crc_avanti(m_s) ^ k_b; m_resto <= m_resto - 8'd1; brutto <= brutto || k_err;
        if (m_resto == 8'd1) begin verifica <= 1'b1; dentro <= 1'b0; end
      end else if (!k_vecchio && !k_testa_no) begin
        m_s <= 32'hFFFF_FFFF; m_u <= k_b ^ crc_campo(k_c) ^ ~k_c; m_n <= k_n; m_resto <= k_n; brutto <= 1'b0;
        dentro <= k_n != 0; verifica <= k_n == 0;
      end else begin                       // da buttare: una lettura vecchia, o una testata che non va
        if (!k_vecchio) begin ep_att[k_p] <= !ep_att[k_p]; n_rilettura <= 1'b1; cade[k_p] <= 1'b1; end
        if (k_ultima) begin cf[cw[LC-1:0]] <= {1'b1, pend + 1'b1}; cw <= cw + 1'b1; pend <= '0; end
      end
    end
  end

  // errore 6: un partecipante che rilegge da troppo tempo senza andare avanti
  logic [BS-1:0]   orologio;
  logic [8:0][1:0] da_quanto;
  logic [8:0]      rilegge;
  always_ff @(posedge clk) begin
    e_fermo <= 1'b0;
    if (azzera) begin orologio <= '0; da_quanto <= '0; rilegge <= '0; end
    else begin
      orologio <= orologio + 1'b1;
      for (int p = 0; p < 9; p++)
        if (avanti[p]) begin rilegge[p] <= 1'b0; da_quanto[p] <= '0; end
        else begin
          if (cade[p]) rilegge[p] <= 1'b1;
          if (orologio == '1 && rilegge[p]) begin
            if (da_quanto[p] == 2'd2) e_fermo <= 1'b1; else da_quanto[p] <= da_quanto[p] + 2'd1;
          end
        end
    end
  end

  // ================================================================ CONSEGNA: testata, poi le righe, una per ciclo
  logic          d_v, d_testa;
  logic [BB:0]   d_resto;
  logic          x_v, x_testa;             // la riga letta dal buffer
  logic [511:0]  x_q;
  logic [15:0]   h_lotto, h_corsa;
  logic [31:0]   h_k;
  logic [7:0]    h_n, h_riga;
  logic [15:0][15:0] cr_l;                 // crediti da dare alla macchina
  logic [4:0]    cr_n;
  wire           x_ferma = x_v && (x_testa ? x_q[140:136] != 0 && cr_n != 0 : o_v && !o_pronto);
  wire           scorre = !x_ferma;
  wire           d_legge = d_v && scorre;
  wire [BB+1:0]  ct = cf[cr[LC-1:0]];
  assign cred_v = cr_n != 0;
  assign cred_lotto = cr_l[0];
  always_ff @(posedge clk) begin
    n_riga <= !azzera && x_v && !x_testa && scorre;
    if (scorre) x_q <= buf_m[r[BB-1:0]];
    if (azzera) begin
      d_v <= 1'b0; x_v <= 1'b0; o_v <= 1'b0; r <= '0; cr <= '0; cr_n <= '0;
    end else begin
      if (o_pronto) o_v <= 1'b0;
      if (cred_v && cred_pronto) begin cr_n <= cr_n - 5'd1; cr_l <= {16'd0, cr_l[15:1]}; end
      if (scorre) begin
        x_v <= d_v; x_testa <= d_testa;
        if (x_v && x_testa) begin
          h_lotto <= x_q[79:64]; h_corsa <= x_q[95:80]; h_k <= x_q[127:96]; h_n <= x_q[135:128]; h_riga <= '0;
          if (x_q[140:136] != 0) begin cr_n <= x_q[140:136]; cr_l <= x_q[511:256]; end
        end else if (x_v) begin
          o_v <= 1'b1; o_lotto <= h_lotto; o_corsa <= h_corsa; o_k <= h_k; o_riga <= h_riga; o_ultima <= h_riga + 8'd1 == h_n;
          o_d <= x_q; h_riga <= h_riga + 8'd1;
        end
      end
      if (d_legge) begin d_testa <= 1'b0; d_resto <= d_resto - 1'b1; r <= r + 1'b1; end
      if (!d_v || (d_legge && d_resto == 1)) begin
        d_v <= 1'b0;
        if (cw != cr) begin
          cr <= cr + 1'b1;
          if (!ct[BB+1]) begin d_v <= 1'b1; d_testa <= 1'b1; d_resto <= ct[BB:0]; end
          else r <= r + (BB+1)'(d_legge) + ct[BB:0];           // righe da buttare
        end
      end
    end
  end

  assign quieto = !acceso && !m_arvalid && in_volo == 0;
endmodule
