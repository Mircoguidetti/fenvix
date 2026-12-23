// La macchina v4 al posto di quella di oggi, dentro la CL della fase 3 così com'è (`fase3/rtl/fnx_cl.sv`, che cerca un
// modulo di nome `fnx_macchina`). docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §2: serve alla sintesi di prova.
//
// Dentro: fnx4_macchina, con le righe e i crediti che le tornano indietro dall'anello. La porta dell'host è quella della
// macchina v4 (fnx4_macchina.sv), con in più la zona 6 dei registri della macchina (h_addr[31:28] = 14):
//   0 freno dell'anello, 16 bit (si scrive solo a motore fermo)   1 righe passate   2 righe per l'host, buttate
//   3 bit 0: la fila ha fermato la macchina almeno una volta
// Differenze dal modulo di oggi: SENZA_MEM è MEM_MASK al contrario; NPREP non serve (la preparazione della v4 è in
// fnx4_passo.sv); o_corre, o_ciclo e t_xslot, che la v4 non ha, servono solo al banco della v2 e qui valgono 0.
module fnx_macchina #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1,
  /* verilator lint_off UNUSEDPARAM */
  parameter int NPREP = 4,
  /* verilator lint_on UNUSEDPARAM */
  parameter int DP = 3,                        // registri fra la decisione di avanzare e i core
  parameter int DT = 2                         // registri fra raccolta o consegna e i core, per verso
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        h_req, h_we,
  input  logic [31:0] h_addr,
  input  logic [63:0] h_wd,
  output logic        h_ack,
  output logic [63:0] h_rd,
  output logic        o_corre,
  output logic [1:0]  o_stato,
  output logic [31:0] o_ciclo,
  output logic [NX*NY-1:0]    t_wep, t_wen, t_mwe, t_xwe,
  output logic [NX*NY*11-1:0] t_wap,
  output logic [NX*NY*8-1:0]  t_wan,
  output logic [NX*NY*17-1:0] t_wdp, t_wdn,
  output logic [NX*NY*15-1:0] t_mwa,
  output logic [NX*NY*16-1:0] t_mwd, t_xslot, t_xval
);
  logic         tx_v, tx_pronto, tx_ultima, rx_v, rx_ultima, cr_v, cr_pronto, cred_v;
  logic [7:0]   tx_a, tx_riga, rx_riga, cr_a;
  logic [15:0]  tx_lotto, tx_corsa, rx_lotto, rx_corsa, cr_lotto, cred_lotto;
  logic [31:0]  tx_k, rx_k;
  logic [511:0] tx_d, rx_d;
  logic [63:0]  m_rd;

  fnx4_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .SENZA_MEM(~MEM_MASK), .DP(DP), .DT(DT)) u_m4 (
    .clk(clk), .rst(rst), .h_req(h_req), .h_we(h_we), .h_addr(h_addr), .h_wd(h_wd), .h_ack(h_ack), .h_rd(m_rd),
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k),
    .tx_riga(tx_riga), .tx_ultima(tx_ultima), .tx_d(tx_d),
    .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto), .cred_v(cred_v), .cred_lotto(cred_lotto),
    .o_stato(o_stato), .o_av(), .o_fine(), .o_errore(), .o_j(),
    .t_wep(t_wep), .t_wen(t_wen), .t_mwe(t_mwe), .t_xwe(t_xwe), .t_wap(t_wap), .t_wan(t_wan), .t_wdp(t_wdp),
    .t_wdn(t_wdn), .t_mwa(t_mwa), .t_mwd(t_mwd), .t_xval(t_xval));
  assign o_corre = 1'b0;
  assign o_ciclo = '0;
  assign t_xslot = '0;

  // ---------------------------------------------------------------- anello e i suoi registri (zona 6)
  logic [15:0] freno;
  logic [31:0] n_righe, n_host;
  logic        piena, q_zona;
  logic [31:0] q_reg;
  wire         zona = h_addr[31:28] == 4'hE;
  always_ff @(posedge clk) begin
    if (rst) freno <= '0;
    else if (h_req && h_we && zona && h_addr[27:0] == 0 && o_stato == 0) freno <= h_wd[15:0];
    q_zona <= zona;
    unique case (h_addr[1:0])
      2'd0: q_reg <= {16'b0, freno};
      2'd1: q_reg <= n_righe;
      2'd2: q_reg <= n_host;
      default: q_reg <= {31'b0, piena};
    endcase
  end
  assign h_rd = q_zona ? {32'b0, q_reg} : m_rd;

  fnx4_anello u_anello (
    .clk(clk), .rst(rst), .freno(freno),
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k),
    .tx_riga(tx_riga), .tx_ultima(tx_ultima), .tx_d(tx_d), .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto),
    .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cred_v(cred_v), .cred_lotto(cred_lotto), .n_righe(n_righe), .n_host(n_host), .piena(piena));
endmodule
