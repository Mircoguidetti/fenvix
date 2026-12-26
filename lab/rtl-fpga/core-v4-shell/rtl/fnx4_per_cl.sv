// The v4 machine inside the CL, for the bridge fnx4_cl.sv, which looks for a module called `fnx_macchina`.
// docs/rtl-fpga/cl-v4-exchange/PIANO.md §2. Lots and credits go out through the ports, to exchange_shell in the top (fnx_cl_f2.sv).
//
// The host port is the one of fnx4_macchina.sv, with one register in front (n_*) and the machine's own (HR = 1), so no wire goes from the
// bridge to the cores: a request of cycle q is answered at cycle q + 7. Requests stay in order, one per cycle.
// Zone 6 of the machine registers (h_addr[31:28] = 14), where the test ring of 24/12 had its registers, reads 0.
module fnx_macchina #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1,      // bit n = 1: core n has its local memory
  /* verilator lint_off UNUSEDPARAM */
  parameter int NPREP = 4,                     // for the v2 machine only: the v4 one prepares by itself (fnx4_passo.sv)
  /* verilator lint_on UNUSEDPARAM */
  parameter int DP = 3,                        // registers between the decision to go on and the cores
  parameter int DT = 2,                        // registers between collection or delivery and the cores, each way
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8,
  parameter int NLOT = 64, parameter int NAG = 256, parameter int NRAC = 4096, parameter int NCON = 4096,
  parameter int NRIGHE = 1024, parameter int P = 4096,
  parameter CAS_STYLE = "block",               // where the mailboxes are: "block" or "distributed"
  parameter int LANE = 0,                      // 1: the machine has the lane, with this latency, crossing and words of program (docs/rtl-fpga/lane-circuit/)
  parameter int LF = 4, parameter int SC = 4, parameter int LPC = 4096
) (
  input  logic        clk,
  input  logic        rst,                     // of the machine only: the shell's, or bit 0 of OCL register 0x30
  input  logic        h_req, h_we,
  input  logic [31:0] h_addr,
  input  logic [63:0] h_wd,
  output logic        h_ack,
  output logic [63:0] h_rd,
  // lots and credits, both ways: to and from the exchange (SCAMBIO.md §4). The machine takes every line it is given
  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]  tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]  rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic        cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic        cred_v, input logic [15:0] cred_lotto,
  // for the benches; o_corre, o_ciclo and t_xslot belong to the v2 machine and are 0 here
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
  logic        n_req, n_we;
  logic [31:0] n_addr;
  logic [63:0] n_wd;
  // the reset too: one register in the bridge, and from here on one near the machine
  (* keep = "true" *) logic m_rst;
  wire         v_req = n_req && !rst;          // the machine sees the reset one cycle later: a request of that cycle is dropped here
  always_ff @(posedge clk) begin
    m_rst <= rst;
    n_req <= h_req && !rst; n_we <= h_we; n_addr <= h_addr; n_wd <= h_wd;
  end

  fnx4_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .SENZA_MEM(~MEM_MASK), .DP(DP), .DT(DT), .HR(1), .CP(CP), .XF(XF), .CN(CN),
                  .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC), .NCON(NCON), .NRIGHE(NRIGHE), .P(P), .CAS_STYLE(CAS_STYLE),
                  .LANE(LANE), .LF(LF), .SC(SC), .LPC(LPC)) u_m4 (
    .clk(clk), .rst(m_rst), .h_req(v_req), .h_we(n_we), .h_addr(n_addr), .h_wd(n_wd), .h_ack(h_ack), .h_rd(h_rd),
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
endmodule
