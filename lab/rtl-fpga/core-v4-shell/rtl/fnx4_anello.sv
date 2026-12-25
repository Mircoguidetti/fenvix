// NON È PIÙ NEL CIRCUITO dal 24/12/2026: al suo posto c'è lo scambio vero (exchange-shell/rtl/exchange_shell.sv). Resta per la storia della sintesi del 24/12.
// L'anello della sintesi di prova (docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §2): rimanda alla macchina v4 le righe e i
// crediti che manda, come farebbe un trasporto con una FPGA sola. Senza, con le porte ferme a zero, il sintetizzatore
// toglierebbe raccolta e consegna. È logica solo della prova: il trasporto vero (PCIM) verrà al suo posto.
//
//   righe:    tx -> registro -> fila -> registro -> rx     (tx_pronto dipende da quanto è piena la fila)
//   crediti:  cr -> registro -> fila -> registro -> cred   (cr_pronto allo stesso modo)
//   righe per l'host (tx_a = 255): si buttano e si contano; all'ultima riga torna un credito con il numero che la riga
//   porta, che quindi deve essere il numero del lotto per chi manda (lo scrive chi carica). Questi crediti passano prima.
//   crediti per l'host (cr_a = 255, lotti di ingressi): si buttano.
// `freno`: cicli di attesa fra una riga e la seguente all'uscita della fila (0: una riga per ciclo); serve alle prove per
// riempire la fila.
module fnx4_anello #(
  parameter int FILA = 5                       // log2 dei posti di ogni fila
) (
  input  logic        clk, rst,
  input  logic [15:0] freno,
  // dalla macchina
  input  logic        tx_v, output logic tx_pronto,
  input  logic [7:0]  tx_a, input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k,
  input  logic [7:0]  tx_riga, input logic tx_ultima, input logic [511:0] tx_d,
  input  logic        cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  // alla macchina
  output logic        rx_v,
  output logic [15:0] rx_lotto, rx_corsa, output logic [31:0] rx_k,
  output logic [7:0]  rx_riga, output logic rx_ultima, output logic [511:0] rx_d,
  output logic        cred_v, output logic [15:0] cred_lotto,
  // conti, dal reset
  output logic [31:0] n_righe, n_host,
  output logic        piena                    // la fila delle righe ha fermato la macchina almeno una volta
);
  localparam int POSTI = 1 << FILA;
  localparam int LARGA = 512 + 1 + 8 + 32 + 16 + 16 + 1;
  // quando `pronto` si abbassa arrivano ancora fino a 3 voci non contate: nel registro d'entrata, presa in questo ciclo, e
  // presa nel prossimo
  localparam logic [FILA:0] SOGLIA = (FILA+1)'(POSTI - 2);

  // ---------------------------------------------------------------- righe
  logic [LARGA-1:0] f [0:POSTI-1];
  logic [LARGA-1:0] e_d, u_d;                  // registro d'entrata e d'uscita: {host, ultima, riga, k, corsa, lotto, dati}
  logic             e_v, u_v;
  logic [FILA:0]    fw, fr;
  logic [15:0]      attesa;
  wire  [FILA:0]    dentro = fw - fr;
  wire              togli = fw != fr && attesa == 0;
  always_ff @(posedge clk) begin
    if (rst) begin
      e_v <= 1'b0; u_v <= 1'b0; fw <= '0; fr <= '0; attesa <= '0; tx_pronto <= 1'b0; piena <= 1'b0;
    end else begin
      tx_pronto <= dentro < SOGLIA;
      if (tx_v && !tx_pronto) piena <= 1'b1;
      e_v <= tx_v && tx_pronto;
      if (e_v) fw <= fw + 1'b1;
      u_v <= togli;
      if (togli) fr <= fr + 1'b1;
      attesa <= togli ? freno : (attesa != 0) ? attesa - 1'b1 : '0;
    end
    e_d <= {tx_a == 8'd255, tx_ultima, tx_riga, tx_k, tx_corsa, tx_lotto, tx_d};
    if (e_v) f[fw[FILA-1:0]] <= e_d;
    u_d <= f[fr[FILA-1:0]];
  end
  wire u_host = u_d[LARGA-1];
  assign rx_v = u_v && !u_host;
  assign {rx_ultima, rx_riga, rx_k, rx_corsa, rx_lotto, rx_d} = u_d[LARGA-2:0];

  // ---------------------------------------------------------------- crediti
  logic [15:0]   g [0:POSTI-1];
  logic [FILA:0] gw, gr;
  logic          c_v;
  logic [15:0]   c_d;
  wire           host_fine = u_v && u_host && rx_ultima;
  wire [FILA:0]  g_dentro = gw - gr;
  always_ff @(posedge clk) begin
    if (rst) begin
      c_v <= 1'b0; gw <= '0; gr <= '0; cr_pronto <= 1'b0; cred_v <= 1'b0; n_righe <= '0; n_host <= '0;
    end else begin
      cr_pronto <= g_dentro < SOGLIA;
      c_v <= cr_v && cr_pronto && cr_a != 8'd255;
      if (c_v) gw <= gw + 1'b1;
      cred_v <= host_fine || gw != gr;
      if (!host_fine && gw != gr) gr <= gr + 1'b1;
      if (rx_v) n_righe <= n_righe + 1'b1;
      if (u_v && u_host) n_host <= n_host + 1'b1;
    end
    c_d <= cr_lotto;
    if (c_v) g[gw[FILA-1:0]] <= c_d;
    cred_lotto <= host_fine ? rx_lotto : g[gr[FILA-1:0]];
  end
endmodule
