// Al posto di fnx_macchina, per provare il ponte da solo (banco_ponte.cpp): a ogni richiesta risponde RIT cicli dopo {~indirizzo,
// indirizzo}, e mostra quello che riceve sulle uscite che il ponte non guarda. Senza una lettura in arrivo h_rd è sporco.
module fnx_macchina #(
  parameter int NX = 1, parameter int NY = 1, parameter int L = 14, parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1, parameter int NPREP = 4, parameter int RIT = 7,
  // sizes of the v4 machine: not used here
  parameter int DP = 0, parameter int DT = 0, parameter int CP = 0, parameter int XF = 0, parameter int CN = 0,
  parameter int NLOT = 0, parameter int NAG = 0, parameter int NRAC = 0, parameter int NCON = 0, parameter int NRIGHE = 0, parameter int P = 0, parameter CAS_STYLE = "",
  parameter int LANE = 0, parameter int LF = 0, parameter int SC = 0, parameter int LPC = 0
) (
  input  logic        clk, rst, h_req, h_we,
  input  logic [31:0] h_addr,
  input  logic [63:0] h_wd,
  output logic        h_ack,
  output logic [63:0] h_rd,
  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]  tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]  rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic        cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic        cred_v, input logic [15:0] cred_lotto,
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
  logic [32:0] a [1:RIT];
  always_ff @(posedge clk) begin
    a[1] <= {h_req && !rst, h_addr};
    for (int d = 2; d <= RIT; d++) a[d] <= {a[d-1][32] && !rst, a[d-1][31:0]};
  end
  assign h_ack = a[RIT][32];
  assign h_rd = h_ack ? {~a[RIT][31:0], a[RIT][31:0]} : 64'hBAD0_BAD0_BAD0_BAD0;
  // o_stato[0]: its reset, for cl-v4-exchange/bench/reset_bench.cpp
  assign {o_corre, o_stato, o_ciclo} = {h_req, h_we, rst, h_addr};
  assign {t_wep, t_wen, t_mwe, t_xwe, t_wap, t_wan, t_mwa} = '0;
  assign {t_mwd, t_xslot, t_xval, t_wdp[15:0]} = h_wd;
  assign t_wdp[16] = 1'b0;
  assign t_wdn = '0;
  // the exchange is left alone: nothing goes out, whatever comes in is not looked at
  assign {tx_v, tx_a, tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d, cr_v, cr_a, cr_lotto} = '0;
endmodule
