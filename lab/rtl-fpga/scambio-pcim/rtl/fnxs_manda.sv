// Scambio fra FPGA, chi manda: righe e crediti della macchina -> messaggi e campanelli nella memoria dell'host (AW, W, B).
// Contratto: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Partecipanti: 0-7 le FPGA, 8 l'host.
//
//   righe -> buffer + CRC -> lotti interi -> PREPARA (posto nell'anello, crediti, testata) -> EMETTI (AW) -> W
//                               crediti in attesa ---^                 campanelli (precedenza) ---^
//
// Un messaggio parte solo se nell'anello c'è posto per tutto. Il campanello viene dopo le righe, sullo stesso AWID.
// Quando `acceso` va a 0 non partono altri indirizzi; quelli già dati ricevono i loro dati, quelli giusti (il campanello può essere già in
// fila), poi `quieto` si alza. Un messaggio fermato a metà resta senza campanello.
module fnxs_manda #(
  parameter int BB = 9,                    // log2 delle righe del buffer
  parameter int CONFERME = 32,             // scritture in volo al più
  parameter logic [23:0] POS0 = '0         // prima posizione (diversa da 0 solo nelle prove)
) (
  input  logic         clk, rst, acceso,
  output logic         quieto, niente,     // niente in volo; niente da mandare (le ripetizioni dei campanelli non contano)
  // configurazione, ferma da acceso
  input  logic [2:0]   me,
  input  logic [3:0]   anello_a,           // log2 delle righe di un anello
  input  logic [15:0]  sessione,
  input  logic [8:0]   attivo,             // senza me stesso
  input  logic [15:0]  attesa,             // cicli che un credito aspetta un messaggio
  input  logic [8:0][63:0] anello, camp,
  // righe della macchina per gli altri partecipanti
  input  logic         tx_v,
  output logic         tx_pronto,
  input  logic         tx_mio,             // la riga è per me stesso: qui si guarda se il lotto è fatto bene, poi torna indietro
  input  logic [7:0]   tx_a, tx_riga,
  input  logic [15:0]  tx_lotto, tx_corsa,
  input  logic [31:0]  tx_k,
  input  logic         tx_ultima,
  input  logic [511:0] tx_d,
  // le righe per me stesso, un ciclo dopo; una sbagliata, e quelle dopo dello stesso lotto, non passano
  output logic         mio_v,
  output logic [15:0]  mio_lotto, mio_corsa,
  output logic [31:0]  mio_k,
  output logic [7:0]   mio_riga,
  output logic         mio_ultima,
  output logic [511:0] mio_d,
  // crediti da ridare agli altri partecipanti
  input  logic         cr_v,
  output logic         cr_pronto,
  input  logic [7:0]   cr_a,
  input  logic [15:0]  cr_lotto,
  // da e verso chi riceve
  input  logic [8:0][23:0] letto_da,       // p ha letto, dal mio anello verso di lui, fino a qui
  output logic [8:0][23:0] coda_da,        // dove scrivo il prossimo messaggio per p
  input  logic [8:0][23:0] letto_mio,      // io ho letto, dall'anello di p, fino a qui
  // eventi: errori e contatori
  output logic         e_bresp, e_spento, e_lotto,
  output logic         n_messaggio, n_riga, n_soli, n_campanello, n_pieno,
  // AXI4, canali di scrittura
  output logic         m_awvalid, input logic m_awready,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen,
  output logic         m_wvalid, input logic m_wready,
  output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, input logic [1:0] m_bresp
);
  `include "fnxs_crc.svh"
  localparam int LD = 6, LM = 2, LF = 3;   // log2: lotti pronti, messaggi pronti, raffiche in attesa dei dati

  logic azzera;                            // tutto tranne il bus riparte da capo a ogni accensione
  assign azzera = rst || !acceso;

  function automatic logic [3:0] parte(input logic [7:0] a);   // numero della macchina -> partecipante; 9 = nessuno
    parte = a == 8'd255 ? 4'd8 : a < 8'd8 ? a[3:0] : 4'd9;
  endfunction
  function automatic logic [23:0] nell_anello(input logic [3:0] a, input logic [23:0] pos);
    nell_anello = pos & ((24'd1 << a) - 24'd1);
  endfunction
  // il primo bit acceso a partire da `da`, a giro su 9
  function automatic logic [3:0] a_giro(input logic [8:0] v, input logic [3:0] da);
    a_giro = 4'd0;
    for (int i = 8; i >= 0; i--) if (v[i]) a_giro = 4'(i);
    for (int i = 8; i >= 0; i--) if (v[i] && 4'(i) >= da) a_giro = 4'(i);
  endfunction

  // ================================================================ righe della macchina -> buffer
  logic         i_v, i_mio, i_ultima;
  logic [7:0]   i_a, i_riga;
  logic [15:0]  i_lotto, i_corsa;
  logic [31:0]  i_k;
  logic [511:0] i_d;
  always_ff @(posedge clk) begin
    i_v <= tx_v && tx_pronto && !azzera;
    i_mio <= tx_mio; i_a <= tx_a; i_riga <= tx_riga; i_lotto <= tx_lotto; i_corsa <= tx_corsa; i_k <= tx_k;
    i_ultima <= tx_ultima; i_d <= tx_d;
  end

  logic         c0_v;                      // il credito appena arrivato
  logic [3:0]   c0_p;
  wire          c0_noto = c0_p != 4'd9 && attivo[c0_p];
  logic         dentro, butta;             // a metà di un lotto; il lotto in corso è da buttare
  logic [7:0]   l_a, l_riga;               // il lotto in corso, e la riga che deve arrivare
  logic [15:0]  l_lotto, l_corsa;
  logic [31:0]  l_k;
  logic [BB:0]  w, w0, r;                  // prossima riga da scrivere, prima del lotto, prossima da leggere
  wire [3:0]    i_p = parte(i_a);
  wire          i_noto = i_mio || (i_p != 4'd9 && attivo[i_p]);
  wire          i_giusta = i_riga != 8'd255 && (dentro
                  ? i_riga == l_riga && i_a == l_a && i_lotto == l_lotto && i_corsa == l_corsa && i_k == l_k
                  : i_riga == 8'd0);
  wire          i_buona = i_v && !butta && i_giusta && i_noto && !i_mio;
  assign mio_v = i_v && i_mio && !butta && i_giusta;
  assign {mio_lotto, mio_corsa, mio_k, mio_riga, mio_ultima, mio_d} = {i_lotto, i_corsa, i_k, i_riga, i_ultima, i_d};
  always_ff @(posedge clk) begin
    e_lotto  <= !azzera && i_v && !butta && !i_giusta;
    e_spento <= !azzera && ((i_v && !butta && i_giusta && !i_noto) || (c0_v && !c0_noto));
    if (azzera) begin dentro <= 1'b0; butta <= 1'b0; w <= '0; w0 <= '0; end
    else if (i_v) begin
      dentro <= !i_ultima;
      l_riga <= i_riga + 8'd1;
      if (!dentro) begin l_a <= i_a; l_lotto <= i_lotto; l_corsa <= i_corsa; l_k <= i_k; end
      butta <= !i_ultima && (butta || !i_giusta || !i_noto);
      if (i_buona) begin
        w <= w + 1'b1;
        if (i_ultima) w0 <= w + 1'b1;
      end else w <= w0;                    // il lotto si butta tutto (per me stesso: w = w0)
    end
  end
  // 4 righe di margine: quelle già accettate che `w` non conta ancora
  wire [BB:0] occupate = w - r;
  logic [LD:0] dw, dr;                     // lotti pronti: scritti, letti
  wire [LD:0] lotti = dw - dr;
  always_ff @(posedge clk)
    tx_pronto <= !azzera && occupate < (BB+1)'((1 << BB) - 4) && lotti < (LD+1)'((1 << LD) - 6);

  logic [511:0] buf_m [0:(1<<BB)-1];
  logic [511:0] buf_q;
  logic         buf_en;
  logic [BB-1:0] buf_ra;
  always_ff @(posedge clk) begin
    if (i_v) buf_m[w[BB-1:0]] <= i_d;
    if (buf_en) buf_q <= buf_m[buf_ra];
  end

  // ---------------------------------------------------------------- CRC delle righe, tre stadi, e lotti pronti
  localparam int BL = 4 + 16 + 16 + 32 + 8 + BB;
  logic [255:0]  y1_p;
  logic [31:0]   y2_b, y3_s;
  logic          y1_v, y2_v, y1_prima, y2_prima, y1_fine, y2_fine, y3_fine;
  logic [BL-1:0] y1_l, y2_l, y3_l;
  always_ff @(posedge clk) begin
    y1_v <= i_buona; y1_prima <= !dentro; y1_fine <= i_buona && i_ultima; y1_p <= crc_pezzi(i_d);
    y1_l <= {i_p, i_lotto, i_corsa, i_k, i_riga + 8'd1, w0[BB-1:0]};
    y2_v <= y1_v; y2_prima <= y1_prima; y2_fine <= y1_fine; y2_b <= crc_unisci(y1_p); y2_l <= y1_l;
    if (y2_v) y3_s <= crc_avanti(y2_prima ? 32'hFFFF_FFFF : y3_s) ^ y2_b;
    y3_fine <= y2_fine; y3_l <= y2_l;
    if (azzera) begin y1_v <= 1'b0; y1_fine <= 1'b0; y2_v <= 1'b0; y2_fine <= 1'b0; y3_fine <= 1'b0; end
  end
  logic [BL+31:0] lf [0:(1<<LD)-1];
  always_ff @(posedge clk) begin
    if (y3_fine) lf[dw[LD-1:0]] <= {y3_l, y3_s};
    if (azzera) dw <= '0; else if (y3_fine) dw <= dw + 1'b1;
  end

  // ================================================================ crediti in attesa: al più 16 per partecipante
  logic [15:0]  c0_l;
  logic [8:0][4:0] cr_n;
  logic [8:0][15:0] cr_eta;
  logic [8:0]   cr_scaduto, cr_c;
  logic         prendi;                    // PREPARA prende tutti i crediti di `t_p`
  logic [3:0]   t_p;
  wire          c0_via = c0_v && (!c0_noto || (cr_n[c0_p] != 5'd16 && !(prendi && t_p == c0_p)));
  wire          c0_scrive = c0_via && c0_noto;
  assign cr_pronto = !c0_v && !azzera;
  always_ff @(posedge clk) begin
    if (azzera) c0_v <= 1'b0;
    else if (cr_pronto) c0_v <= cr_v;
    else if (c0_via) c0_v <= 1'b0;
    if (cr_pronto) begin c0_p <= parte(cr_a); c0_l <= cr_lotto; end
    for (int p = 0; p < 9; p++) begin
      if (azzera || (prendi && t_p == 4'(p))) begin cr_n[p] <= '0; cr_eta[p] <= '0; end
      else begin
        if (c0_scrive && c0_p == 4'(p)) cr_n[p] <= cr_n[p] + 5'd1;
        if (cr_n[p] != 0 && cr_eta[p] != 16'hFFFF) cr_eta[p] <= cr_eta[p] + 16'd1;
      end
      cr_scaduto[p] <= !azzera && !(prendi && t_p == 4'(p)) && cr_n[p] != 0 && (cr_eta[p] >= attesa || cr_n[p] == 5'd16);
    end
  end
  always_comb for (int p = 0; p < 9; p++) cr_c[p] = cr_n[p] != 0;
  // sedici memorie piccole, una per posto della testata: così si leggono tutti insieme
  logic [255:0] cr_tutti;
  generate for (genvar g = 0; g < 16; g++) begin : g_cr
    logic [15:0] m [0:15];
    always_ff @(posedge clk) if (c0_scrive && cr_n[c0_p][3:0] == 4'(g)) m[c0_p] <= c0_l;
    assign cr_tutti[g*16 +: 16] = 5'(g) < cr_n[t_p] ? m[t_p] : 16'd0;
  end endgenerate

  // ================================================================ PREPARA: un messaggio ogni 4 cicli
  typedef enum logic [1:0] {P_SCEGLI, P_CONTA, P_DECIDI, P_FAI} p_stato_t;
  p_stato_t     ps;
  logic         turno;                     // 1: guarda prima i soli crediti
  logic         t_dati;
  logic [3:0]   giro_cr;
  logic [BL+27:0] t_l;                     // il lotto in testa, senza il partecipante
  logic [23:0]  t_usati;
  logic [8:0]   t_righe;                   // testata compresa
  logic [8:0][23:0] coda;                  // prossima posizione da occupare
  wire [31:0]   t_s = t_l[31:0];
  wire [BB-1:0] t_w = t_l[32 +: BB];
  wire [7:0]    t_n = t_l[32+BB +: 8];
  wire [31:0]   t_k = t_l[40+BB +: 32];
  wire [15:0]   t_corsa = t_l[72+BB +: 16];
  wire [15:0]   t_lotto = t_l[88+BB +: 16];
  wire [BL+31:0] testa = lf[dr[LD-1:0]];

  localparam int BM = 1 + 4 + 24 + 9 + BB; // {solo crediti, partecipante, posizione, righe, prima riga nel buffer}
  logic [LM:0]  mw, mr, hr;                // messaggi pronti: scritti, letti da EMETTI, testate lette da W
  logic [2:0]   z_n;                       // messaggi fra PREPARA e la fila
  wire [LM:0]   m_occ = mw - hr;
  wire          m_posto = 4'(m_occ) + 4'(z_n) < 4'(1 << LM);
  assign prendi = ps == P_FAI;
  wire          t_pieno = t_usati + 24'(t_righe) > (24'd1 << anello_a);
  logic         senza_posto;               // l'ultimo tentativo del lotto in testa
  always_ff @(posedge clk) begin
    n_pieno <= !azzera && senza_posto;
    if (azzera) senza_posto <= 1'b0; else if (ps == P_DECIDI && t_dati) senza_posto <= t_pieno;
    if (azzera) begin
      ps <= P_SCEGLI; turno <= 1'b0; giro_cr <= '0; dr <= '0;
      for (int p = 0; p < 9; p++) coda[p] <= POS0;
    end else case (ps)
      P_SCEGLI: begin
        t_l <= testa[BL+27:0];
        if (m_posto) begin
          turno <= !turno && dw != dr;     // un lotto e poi, se ce ne sono di scaduti, dei crediti
          if (!turno && dw != dr) begin
            t_dati <= 1'b1; t_p <= testa[BL+31 -: 4]; ps <= P_CONTA;
          end else if (cr_scaduto != 0) begin
            t_dati <= 1'b0; t_p <= a_giro(cr_scaduto, giro_cr); ps <= P_CONTA;
          end
        end
      end
      P_CONTA: begin
        if (!t_dati) giro_cr <= t_p == 4'd8 ? 4'd0 : t_p + 4'd1;
        t_usati <= coda[t_p] - letto_da[t_p];
        t_righe <= t_dati ? {1'b0, t_n} + 9'd1 : 9'd1;
        ps <= P_DECIDI;
      end
      P_DECIDI: ps <= t_pieno ? P_SCEGLI : P_FAI;
      default: begin
        coda[t_p] <= coda[t_p] + 24'(t_righe);
        if (t_dati) dr <= dr + 1'b1;
        ps <= P_SCEGLI;
      end
    endcase
  end
  assign coda_da = coda;

  // ---------------------------------------------------------------- testata, e il suo CRC in tre stadi
  logic         z1_v, z2_v, z3_v;
  /* verilator lint_off UNUSEDSIGNAL */  // i byte del crc si riscrivono
  logic [511:0] z1_h, z2_h, z3_h;
  /* verilator lint_on UNUSEDSIGNAL */
  logic [31:0]  z1_s, z2_s, z3_c;
  logic [255:0] z2_p;
  logic [BM-1:0] z1_m, z2_m, z3_m;
  assign z_n = 3'(z1_v) + 3'(z2_v) + 3'(z3_v) + 3'(ps != P_SCEGLI);
  always_ff @(posedge clk) begin
    z1_v <= prendi && !azzera; z2_v <= z1_v && !azzera; z3_v <= z2_v && !azzera;
    z1_h <= {cr_tutti, 64'd0, 32'd0, 16'd0, 3'd0, cr_n[t_p], t_dati ? t_n : 8'd0,
             t_dati ? {t_k, t_corsa, t_lotto} : 64'd0, 5'd0, me, coda[t_p], sessione, 16'h5846};
    z1_s <= t_dati ? t_s : 32'hFFFF_FFFF;
    z1_m <= {!t_dati, t_p, coda[t_p], t_righe, t_w};
    z2_h <= z1_h; z2_m <= z1_m; z2_p <= crc_pezzi(z1_h); z2_s <= crc_avanti(z1_s);
    z3_h <= z2_h; z3_m <= z2_m; z3_c <= ~(crc_unisci(z2_p) ^ z2_s);
  end
  logic [511:0]  hf [0:(1<<LM)-1];
  logic [BM-1:0] mf [0:(1<<LM)-1];
  always_ff @(posedge clk) begin
    if (z3_v) begin
      hf[mw[LM-1:0]] <= {z3_h[511:192], z3_c, z3_h[159:0]};
      mf[mw[LM-1:0]] <= z3_m;
    end
    if (azzera) mw <= '0; else if (z3_v) mw <= mw + 1'b1;
  end

  // ================================================================ campanelli da suonare
  typedef enum logic [1:0] {E_SCEGLI, E_CAMP, E_RIGHE} e_stato_t;
  e_stato_t     es;                        // EMETTI, qui sotto
  logic [3:0]   e_p;
  logic [8:0]   suona, ripeti;             // cose nuove da dire; ripetizioni
  logic [8:0][23:0] coda_detta, letto_detto;
  logic [8:0]   cadenza;
  logic [3:0]   giro_rip, giro_s;
  logic         cerca;
  logic [8:0]   letto_tanto;               // da ridire prima che chi scrive resti senza posto
  always_ff @(posedge clk)
    for (int p = 0; p < 9; p++)
      letto_tanto[p] <= !azzera && !(es == E_CAMP && e_p == 4'(p)) && letto_mio[p] - letto_detto[p] >= (24'd1 << anello_a) >> 2;

  // ================================================================ EMETTI: gli indirizzi
  logic [63:0]  e_base;
  logic [23:0]  e_pos;
  logic [8:0]   e_resto;
  logic         e_prima, e_soli;
  logic [LM-1:0] e_h;                      // la sua testata
  logic [BB-1:0] e_w;
  logic [$clog2(CONFERME+1)-1:0] in_volo;
  // raffiche che aspettano i dati, dal ciclo in cui l'indirizzo si alza (AXI4: WVALID non deve aspettare AWREADY): {campanello, prima, battute, prima riga nel buffer, letto e coda o numero della testata}
  localparam int BF = 1 + 1 + 7 + BB + 48;
  logic [BF-1:0] ff [0:(1<<LF)-1];
  logic [LF:0]   fw, fr;
  wire [LF:0]    f_occ = fw - fr;
  wire          aw_ok = m_awvalid && m_awready;
  wire          emetti_ok = (!m_awvalid || m_awready) && f_occ < (LF+1)'(1 << LF)
                            && 32'(in_volo) + 32'(m_awvalid) < CONFERME;
  wire [6:0]    al_4k = 7'd64 - {1'b0, e_pos[5:0]};
  wire [6:0]    e_len = e_resto > 9'(al_4k) ? al_4k : e_resto[6:0];
  wire [8:0]    da_suonare = suona | ripeti;
  wire [3:0]    s_p = a_giro(da_suonare, giro_s);
  wire [BM-1:0] mt = mf[mr[LM-1:0]];
  wire [3:0]    mt_p = mt[BB+33 +: 4];
  always_ff @(posedge clk) begin
    n_campanello <= 1'b0; n_messaggio <= 1'b0; n_soli <= 1'b0;
    // il bus: non si azzera spegnendo
    if (rst) begin m_awvalid <= 1'b0; fw <= '0; in_volo <= '0; e_bresp <= 1'b0; end
    else begin
      if (m_awready) m_awvalid <= 1'b0;
      in_volo <= in_volo + ($bits(in_volo))'(aw_ok) - ($bits(in_volo))'(m_bvalid);
      e_bresp <= m_bvalid && m_bresp != 2'd0;
    end
    if (azzera) begin
      es <= E_SCEGLI; suona <= '0; ripeti <= '0; mr <= '0; giro_s <= '0; giro_rip <= '0; cadenza <= '0; cerca <= 1'b0;
      for (int p = 0; p < 9; p++) begin coda_detta[p] <= POS0; letto_detto[p] <= POS0; end
    end else begin
      // una ripetizione ogni 512 cicli, a giro sui partecipanti attivi
      cadenza <= cadenza + 9'd1;
      if (cadenza == '1) cerca <= 1'b1;
      if (cerca) begin
        giro_rip <= giro_rip == 4'd8 ? 4'd0 : giro_rip + 4'd1;
        if (attivo[giro_rip]) begin ripeti[giro_rip] <= 1'b1; cerca <= 1'b0; end
      end
      suona <= suona | (letto_tanto & attivo);
      case (es)
        E_SCEGLI:
          if (da_suonare != 0) begin
            e_p <= s_p; e_base <= camp[s_p]; giro_s <= s_p == 4'd8 ? 4'd0 : s_p + 4'd1;
            es <= E_CAMP;
          end else if (mw != mr) begin
            {e_soli, e_p, e_pos, e_resto, e_w} <= mt;
            e_base <= anello[mt_p]; e_prima <= 1'b1; e_h <= mr[LM-1:0]; mr <= mr + 1'b1;
            es <= E_RIGHE;
          end
        E_CAMP:
          if (emetti_ok) begin
            m_awvalid <= 1'b1; m_awlen <= 8'd0; m_awaddr <= e_base | {58'd0, me, 3'd0};
            fw <= fw + 1'b1;
            ff[fw[LF-1:0]] <= {1'b1, 1'b0, 7'd1, {BB{1'b0}}, letto_mio[e_p], coda_detta[e_p]};
            letto_detto[e_p] <= letto_mio[e_p];
            suona[e_p] <= 1'b0; ripeti[e_p] <= 1'b0;
            n_campanello <= 1'b1;
            es <= E_SCEGLI;
          end
        default:
          if (emetti_ok) begin
            m_awvalid <= 1'b1; m_awlen <= {1'b0, e_len} - 8'd1;
            m_awaddr <= e_base | {34'd0, nell_anello(anello_a, e_pos), 6'd0};
            fw <= fw + 1'b1;
            ff[fw[LF-1:0]] <= {1'b0, e_prima, e_len, e_w, 48'(e_h)};
            e_prima <= 1'b0; e_pos <= e_pos + 24'(e_len); e_resto <= e_resto - 9'(e_len);
            e_w <= e_w + BB'(e_len) - BB'(e_prima);
            if (e_resto == 9'(e_len)) begin
              coda_detta[e_p] <= e_pos + 24'(e_len); suona[e_p] <= 1'b1;
              n_messaggio <= 1'b1; n_soli <= e_soli;
              es <= E_SCEGLI;
            end
          end
      endcase
    end
  end

  // ================================================================ W: i dati, dopo il loro indirizzo e nello stesso ordine
  logic          g_v, g_camp, g_prima;     // la raffica in corso
  logic [6:0]    g_resto;
  logic [BB-1:0] g_w;
  logic [47:0]   g_c;
  logic          s_v, s_camp, s_prima, s_ultima;
  logic [511:0]  s_h;
  wire           scorre = !m_wvalid || m_wready;
  wire           g_ultima = g_resto == 7'd1;
  wire           g_riga = g_v && !g_camp && !g_prima;
  assign buf_en = scorre && g_riga;
  assign buf_ra = g_w;
  always_ff @(posedge clk) begin
    n_riga <= buf_en && !azzera;
    if (azzera) r <= '0; else if (buf_en) r <= r + 1'b1;
    if (azzera) hr <= '0; else if (scorre && g_v && g_prima) hr <= hr + 1'b1;
    if (rst) begin g_v <= 1'b0; fr <= '0; s_v <= 1'b0; m_wvalid <= 1'b0; end
    else begin
      if (scorre) begin
        s_v <= g_v; s_camp <= g_camp; s_prima <= g_prima; s_ultima <= g_ultima;
        s_h <= g_camp ? {8{sessione, g_c}} : hf[g_c[LM-1:0]];
        m_wvalid <= s_v; m_wlast <= s_ultima;
        m_wdata <= s_camp || s_prima ? s_h : buf_q;
        m_wstrb <= s_camp ? 64'hFF << {me, 3'd0} : '1;
        if (g_v) begin
          g_resto <= g_resto - 7'd1; g_prima <= 1'b0;
          if (!g_prima) g_w <= g_w + 1'b1;
        end
      end
      if (!g_v || (scorre && g_ultima)) begin
        g_v <= fw != fr;
        {g_camp, g_prima, g_resto, g_w, g_c} <= ff[fr[LF-1:0]];
        if (fw != fr) fr <= fr + 1'b1;
      end
    end
  end

  assign quieto = !acceso && !m_awvalid && fw == fr && !g_v && !s_v && !m_wvalid && in_volo == 0;
  always_ff @(posedge clk)
    niente <= !azzera && !tx_v && !i_v && !dentro && !y1_v && !y2_v && !y3_fine && dw == dr && !c0_v && cr_c == 0
              && z_n == 0 && mw == mr && es != E_RIGHE && suona == 0 && letto_tanto == 0;
endmodule
