// Al posto di fnx_macchina, per provare il ponte da solo (banco_ponte.cpp): a ogni richiesta risponde RIT cicli dopo {~indirizzo,
// indirizzo}, e mostra quello che riceve sulle uscite che il ponte non guarda. Senza una lettura in arrivo h_rd è sporco.
module fnx_macchina #(
  parameter int NX = 1, parameter int NY = 1, parameter int L = 14, parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1, parameter int NPREP = 4, parameter int RIT = 7
) (
  input  logic        clk, rst, h_req, h_we,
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
  logic [32:0] a [1:RIT];
  always_ff @(posedge clk) begin
    a[1] <= {h_req && !rst, h_addr};
    for (int d = 2; d <= RIT; d++) a[d] <= {a[d-1][32] && !rst, a[d-1][31:0]};
  end
  assign h_ack = a[RIT][32];
  assign h_rd = h_ack ? {~a[RIT][31:0], a[RIT][31:0]} : 64'hBAD0_BAD0_BAD0_BAD0;
  assign {o_corre, o_stato, o_ciclo} = {h_req, h_we, 1'b0, h_addr};
  assign {t_wep, t_wen, t_mwe, t_xwe, t_wap, t_wan, t_mwa} = '0;
  assign {t_mwd, t_xslot, t_xval, t_wdp[15:0]} = h_wd;
  assign t_wdp[16] = 1'b0;
  assign t_wdn = '0;
endmodule
