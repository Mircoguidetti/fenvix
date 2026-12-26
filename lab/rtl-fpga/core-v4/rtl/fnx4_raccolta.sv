// La raccolta: porta i valori delle code degli XSEND nelle righe dei lotti in uscita, e manda le righe
// (ISA-v4 §5.1; PROGETTO-core-v4.md §2.3).
//
// La guida una tabella fissa di passi (carica4.py): {corsie, ultimo, riga, lotto, quando}; ogni corsia
// {parola, toglie, core, v}. Un passo parte quando l'XSEND emesso al ciclo `quando` del suo periodo è nella coda: lo dice
// il conto dei cicli emessi L + DP cicli fa (`atterra`), nessun segnale torna dai core. Non si ferma per altri motivi: il
// posto nella memoria di uscita (Q copie per lotto) lo garantisce il credito.
// Fra la raccolta e le code dei core ci sono DT registri all'andata (`x_togli`) e DT al ritorno (`x_testa`): la sintesi può
// spandere i due segnali su tutto il chip. La tabella non cambia; il caricatore aggiunge DT al conto delle code, 2 DT allo scambio (altri DT li aggiunge la consegna).
module fnx4_raccolta #(
  parameter int N = 9, parameter int CN = 8, parameter int DT = 1, parameter int NLOT = 64, parameter int NRAC = 4096, parameter int NRIGHE = 1024
) (
  input  logic        clk, rst,
  input  logic        prep_inizio,
  input  logic [31:0] j, input logic [15:0] corsa,
  input  logic        atterra, atterra_fine,
  input  logic [$clog2(NRAC):0] n_passi,
  input  logic [2:0]  q_max,
  // code dei core
  input  logic [15:0] x_testa [N],
  output logic [N-1:0] x_togli,
  // un lotto è completo
  output logic        partito_v, output logic [$clog2(NLOT)-1:0] partito_l,
  output logic        vuota,                 // tutti i passi dei periodi emessi sono fatti
  // tabelle, scritte dall'host a motore fermo
  input  logic        tr_we, input logic [$clog2(NRAC)+1:0] tr_wa, input logic [63:0] tr_wd,   // {passo, pezzo}
  input  logic        dp_we, input logic [$clog2(NLOT):0] dp_wa, input logic [63:0] dp_wd,     // {lotto, parte}
  // righe in uscita
  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a,                  // FPGA che riceve, 255 l'host
  output logic [15:0] tx_lotto,              // numero del lotto per chi riceve
  output logic [15:0] tx_corsa,
  output logic [31:0] tx_k,
  output logic [7:0]  tx_riga,
  output logic        tx_ultima,
  output logic [511:0] tx_d
);
  localparam int LB = $clog2(NLOT), RB = $clog2(NRAC), HB = $clog2(NRIGHE);
  localparam int BT = 33 + 18 * CN;          // bit di un passo
  localparam int NP = (BT + 63) / 64;        // pezzi da 64 bit
  localparam int FB = LB + 2;                // lotti da mandare: al più NLOT x 4
  localparam int NB = N > 1 ? $clog2(N) : 1; // bit che bastano per il numero di un core

  // ---------------------------------------------------------------- tabella dei passi
  logic [RB-1:0]   ir, ir_n;
  logic [NP*64-1:0] pw;
  /* verilator lint_off UNUSEDSIGNAL */
  wire [NP*64-1:0] pu = pw;                  // l'ultimo pezzo ha bit non usati
  /* verilator lint_on UNUSEDSIGNAL */
  generate
    for (genvar i = 0; i < NP; i++) begin : g_tr
      logic [63:0] tr [0:NRAC-1];
      always_ff @(posedge clk) begin
        if (tr_we && tr_wa[1:0] == 2'(i)) tr[tr_wa[2 +: RB]] <= tr_wd;
        pw[i*64 +: 64] <= tr[ir_n];
      end
    end
  endgenerate
  wire [15:0]   p_quando = pu[15:0];
  wire [LB-1:0] p_lotto = pu[16 +: LB];
  wire [7:0]    p_riga = pu[29:22];
  wire          p_ultimo = pu[32];

  // ---------------------------------------------------------------- quando si può: cicli atterrati contro `quando`
  logic [15:0]       ta;                     // cicli atterrati del periodo che sta atterrando
  logic signed [2:0] rel;                    // periodo che atterra meno periodo dei passi (-1: i passi sono avanti)
  logic [31:0]       kw;                     // Vcycle dei passi
  wire parte = !prep_inizio && n_passi != 0 && (rel > 0 || (rel == 0 && ta > p_quando)) ;
  wire finale = ({1'b0, ir} + 1'b1) == n_passi;
  assign ir_n = prep_inizio ? '0 : parte ? (finale ? '0 : ir + 1'b1) : ir;
  always_ff @(posedge clk) begin
    ir <= ir_n;
    // with no steps there is nothing to be behind of: if `rel` went on counting periods, the steps of the next program would start as soon as the host writes them
    if (rst || prep_inizio || n_passi == 0) begin ta <= '0; rel <= '0; kw <= j; end
    else begin
      if (atterra) ta <= atterra_fine ? '0 : ta + 1'b1;
      rel <= rel + (atterra_fine ? 3'sd1 : 3'sd0) - ((parte && finale) ? 3'sd1 : 3'sd0);
      if (parte && finale) kw <= kw + 1;
    end
  end

  // ---------------------------------------------------------------- il passo che parte viaggia con i suoi valori
  typedef struct packed {
    logic             v, ultimo;
    logic [LB-1:0]    lotto;
    logic [7:0]       riga;
    logic [31:0]      k;
    logic [18*CN-1:0] corsie;                // {parola [17:13], toglie [12], core [11:1], v [0]}
  } passo_t;
  // registri veri, non una memoria a scorrimento (SRL): `togli` e `testa` viaggiano sul chip, e da `passo` parte la scelta fra i core
  (* shreg_extract = "no" *) passo_t       passo [1:2*DT];
  (* shreg_extract = "no" *) logic [N-1:0] togli [1:DT];
  (* shreg_extract = "no" *) logic [15:0]  testa [1:DT][N];
  logic         in_viaggio;
  always_ff @(posedge clk) begin
    passo[1] <= '{v: parte, ultimo: p_ultimo, lotto: p_lotto, riga: p_riga, k: kw, corsie: pu[33 +: 18*CN]};
    for (int n = 0; n < N; n++) begin
      togli[1][n] <= 1'b0;
      for (int i = 0; i < CN; i++)
        if (parte && pu[33 + 18*i] && pu[34 + 18*i +: 11] == 11'(n) && pu[45 + 18*i]) togli[1][n] <= 1'b1;
    end
    testa[1] <= x_testa;
    for (int d = 2; d <= DT; d++) begin togli[d] <= togli[d-1]; testa[d] <= testa[d-1]; end
    for (int d = 2; d <= 2 * DT; d++) passo[d] <= passo[d-1];
    if (rst) begin
      for (int d = 1; d <= DT; d++) togli[d] <= '0;
      for (int d = 1; d <= 2 * DT; d++) passo[d].v <= 1'b0;
    end
  end
  assign x_togli = togli[DT];
  always_comb begin
    in_viaggio = 1'b0;
    for (int d = 1; d <= 2 * DT; d++) in_viaggio |= passo[d].v;
  end
  wire passo_t p = passo[2*DT];

  // ---------------------------------------------------------------- stadio 1: valori delle corsie
  logic          a_v, a_ultimo;
  logic [LB-1:0] a_lotto;
  logic [7:0]    a_riga;
  logic [31:0]   a_k;
  logic [CN-1:0] a_cv;
  logic [4:0]    a_cp [CN];
  logic [15:0]   a_cd [CN];
  always_ff @(posedge clk) begin
    a_v <= p.v && !rst;
    a_ultimo <= p.ultimo; a_lotto <= p.lotto; a_riga <= p.riga; a_k <= p.k;
    for (int i = 0; i < CN; i++) begin
      a_cv[i] <= p.corsie[18*i];
      a_cp[i] <= p.corsie[18*i + 13 +: 5];
      a_cd[i] <= ({1'b0, p.corsie[18*i + 1 +: 11]} < 12'(N)) ? testa[DT][p.corsie[18*i + 1 +: NB]] : 16'd0;
    end
  end

  // ---------------------------------------------------------------- partenze: {righe, base} e {numero per chi riceve, a chi}
  logic [23:0] d_forma [0:NLOT-1];
  logic [23:0] d_capo [0:NLOT-1];
  logic [1:0]  copia [0:NLOT-1];             // copia (0 .. Q-1) che si sta riempiendo
  logic [HB-1:0] inizio [0:NLOT-1];          // la sua prima riga
  always_ff @(posedge clk) begin
    if (dp_we && !dp_wa[0]) d_forma[dp_wa[LB:1]] <= dp_wd[23:0];
    if (dp_we && dp_wa[0]) d_capo[dp_wa[LB:1]] <= dp_wd[23:0];
  end
  wire a_giro = {1'b0, copia[a_lotto]} + 3'd1 == q_max;
  always_ff @(posedge clk) begin
    if (dp_we && !dp_wa[0]) begin copia[dp_wa[LB:1]] <= '0; inizio[dp_wa[LB:1]] <= dp_wd[HB-1:0]; end
    else if (a_v && a_ultimo) begin
      copia[a_lotto] <= a_giro ? 2'd0 : copia[a_lotto] + 2'd1;
      inizio[a_lotto] <= a_giro ? d_forma[a_lotto][HB-1:0] : inizio[a_lotto] + HB'(d_forma[a_lotto][23:16]);
    end
  end

  // ---------------------------------------------------------------- stadio 2: scrittura nella memoria di uscita
  logic          b_v, b_ultimo;
  logic [LB-1:0] b_lotto;
  logic [HB-1:0] b_ind, b_inizio;
  logic [31:0]   b_k, b_we;
  logic [511:0]  b_d;
  always_ff @(posedge clk) begin
    b_v <= a_v && !rst; b_ultimo <= a_ultimo; b_lotto <= a_lotto; b_k <= a_k;
    b_inizio <= inizio[a_lotto];
    b_ind <= inizio[a_lotto] + HB'(a_riga);
    b_we <= '0; b_d <= '0;
    for (int i = 0; i < CN; i++) if (a_cv[i]) begin
      b_we[a_cp[i]] <= 1'b1;
      b_d[a_cp[i]*16 +: 16] <= a_cd[i];
    end
  end
  assign partito_v = b_v && b_ultimo;
  assign partito_l = b_lotto;
  assign vuota = (n_passi == 0 || (rel == 0 && ta == 0)) && !in_viaggio && !a_v && !b_v;

  logic [HB-1:0] m_ra;
  logic          m_en;
  logic [511:0]  m_q;
  generate
    for (genvar i = 0; i < 32; i++) begin : g_mem
      logic [15:0] m [0:NRIGHE-1];
      always_ff @(posedge clk) begin
        if (b_v && b_we[i]) m[b_ind] <= b_d[i*16 +: 16];
        if (m_en) m_q[i*16 +: 16] <= m[m_ra];
      end
    end
  endgenerate

  // ---------------------------------------------------------------- lotti pronti da mandare, in ordine
  logic [LB+HB+15+32:0] fl [0:(1<<FB)-1];    // {corsa, k, prima riga, lotto}
  logic [FB:0] fw, fr;
  always_ff @(posedge clk) begin
    if (partito_v) fl[fw[FB-1:0]] <= {corsa, b_k, b_inizio, b_lotto};
    if (rst) fw <= '0; else if (partito_v) fw <= fw + 1'b1;
  end
  wire [LB+HB+15+32:0] ft = fl[fr[FB-1:0]];
  wire [LB-1:0] fl_lotto = ft[LB-1:0];
  logic [7:0] riga;                          // riga del lotto in testa che si legge adesso
  wire  c_e = fw != fr;
  wire  scorre = !tx_v || tx_pronto;
  wire  ultima_r = (riga + 1'b1) == d_forma[fl_lotto][23:16];
  assign m_en = scorre && c_e;
  assign m_ra = ft[LB +: HB] + HB'(riga);
  always_ff @(posedge clk) begin
    if (rst) begin fr <= '0; riga <= '0; tx_v <= 1'b0; end
    else if (scorre) begin
      tx_v <= c_e;
      if (c_e) begin
        riga <= ultima_r ? '0 : riga + 1'b1;
        if (ultima_r) fr <= fr + 1'b1;
      end
    end
    if (m_en) begin
      tx_a <= d_capo[fl_lotto][7:0]; tx_lotto <= d_capo[fl_lotto][23:8];
      tx_corsa <= ft[LB+HB+32 +: 16]; tx_k <= ft[LB+HB +: 32]; tx_riga <= riga; tx_ultima <= ultima_r;
    end
  end
  assign tx_d = m_q;
endmodule
