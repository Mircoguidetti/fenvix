// The FPGA-to-FPGA exchange (fnxs_exchange) with the ports of the AWS F2 shell. Same module for the v4 core and for the alternative
// core ("road B"): both hand over lots and credits through the same signals.
// Contract: docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Design: docs/rtl-fpga/exchange-shell/PIANO.md.
//
//   shell OCL  -> exchange_ocl_tap -> registers of the exchange at BASE + 4 * register (0x200-0x3FF, 104 used)
//                                  -> cl_ocl_*: the OCL port of the CL, unchanged
//   core      <-> fnxs_exchange <-> exchange_skid on the five AXI channels <-> cl_sh_pcim_* / sh_cl_pcim_*
//
// Clock: clk_main_a0. `rst_n`: rst_main_n after the two flops of the top. It must never act while the bus is busy, and it is NOT the
// reset of the core, which stays separate (contract, rule 7).
// Because of the slices, bit 2 of register 3 ("nothing to send") means "handed to the slice", not "AWVALID is up at the shell".
// Shell ports have the names of cl_ports.vh.
module exchange_shell #(
  parameter logic [31:0] BASE = 32'h200,
  parameter logic [23:0] POS0 = '0             // tests only: first position in the rings
) (
  input  logic         clk, rst_n,
  // core side: the ports of fnxs_exchange. With the v4 core rx_pronto is tied to 1
  input  logic         tx_v, output logic tx_pronto,
  input  logic [7:0]   tx_a, input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k,
  input  logic [7:0]   tx_riga, input logic tx_ultima, input logic [511:0] tx_d,
  input  logic         cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  output logic         rx_v, input logic rx_pronto,
  output logic [15:0]  rx_lotto, rx_corsa, output logic [31:0] rx_k,
  output logic [7:0]   rx_riga, output logic rx_ultima, output logic [511:0] rx_d,
  output logic         cred_v, output logic [15:0] cred_lotto,
  // OCL from the shell
  input  logic [31:0]  ocl_cl_awaddr, input logic ocl_cl_awvalid, output logic cl_ocl_awready,
  input  logic [31:0]  ocl_cl_wdata, input logic [3:0] ocl_cl_wstrb, input logic ocl_cl_wvalid, output logic cl_ocl_wready,
  output logic [1:0]   cl_ocl_bresp, output logic cl_ocl_bvalid, input logic ocl_cl_bready,
  input  logic [31:0]  ocl_cl_araddr, input logic ocl_cl_arvalid, output logic cl_ocl_arready,
  output logic [31:0]  cl_ocl_rdata, output logic [1:0] cl_ocl_rresp, output logic cl_ocl_rvalid, input logic ocl_cl_rready,
  // OCL to the CL (names of fnx_cl)
  output logic [31:0]  ocl_awaddr, output logic ocl_awvalid, input logic ocl_awready,
  output logic [31:0]  ocl_wdata, output logic [3:0] ocl_wstrb, output logic ocl_wvalid, input logic ocl_wready,
  input  logic [1:0]   ocl_bresp, input logic ocl_bvalid, output logic ocl_bready,
  output logic [31:0]  ocl_araddr, output logic ocl_arvalid, input logic ocl_arready,
  input  logic [31:0]  ocl_rdata, input logic [1:0] ocl_rresp, input logic ocl_rvalid, output logic ocl_rready,
  // PCIM to the shell
  output logic [15:0]  cl_sh_pcim_awid, output logic [63:0] cl_sh_pcim_awaddr, output logic [7:0] cl_sh_pcim_awlen,
  output logic [2:0]   cl_sh_pcim_awsize, output logic [1:0] cl_sh_pcim_awburst, output logic [3:0] cl_sh_pcim_awcache,
  output logic         cl_sh_pcim_awlock, output logic [2:0] cl_sh_pcim_awprot, output logic [3:0] cl_sh_pcim_awqos,
  output logic [54:0]  cl_sh_pcim_awuser, output logic cl_sh_pcim_awvalid, input logic sh_cl_pcim_awready,
  output logic [15:0]  cl_sh_pcim_wid, output logic [511:0] cl_sh_pcim_wdata, output logic [63:0] cl_sh_pcim_wstrb,
  output logic         cl_sh_pcim_wlast, output logic [63:0] cl_sh_pcim_wuser, output logic cl_sh_pcim_wvalid,
  input  logic         sh_cl_pcim_wready,
  input  logic [15:0]  sh_cl_pcim_bid, input logic [1:0] sh_cl_pcim_bresp, input logic sh_cl_pcim_bvalid,
  output logic         cl_sh_pcim_bready,
  output logic [15:0]  cl_sh_pcim_arid, output logic [63:0] cl_sh_pcim_araddr, output logic [7:0] cl_sh_pcim_arlen,
  output logic [2:0]   cl_sh_pcim_arsize, output logic [1:0] cl_sh_pcim_arburst, output logic [3:0] cl_sh_pcim_arcache,
  output logic         cl_sh_pcim_arlock, output logic [2:0] cl_sh_pcim_arprot, output logic [3:0] cl_sh_pcim_arqos,
  output logic [54:0]  cl_sh_pcim_aruser, output logic cl_sh_pcim_arvalid, input logic sh_cl_pcim_arready,
  input  logic [15:0]  sh_cl_pcim_rid, input logic [511:0] sh_cl_pcim_rdata, input logic [1:0] sh_cl_pcim_rresp,
  input  logic         sh_cl_pcim_rlast, input logic sh_cl_pcim_rvalid, output logic cl_sh_pcim_rready
);
  wire         rst = !rst_n;

  // ---------------------------------------------------------------- registers
  logic        c_req, c_we;
  logic [6:0]  c_addr;
  logic [31:0] c_wd, c_rd;
  exchange_ocl_tap #(.BASE(BASE)) tap (
    .clk, .rst,
    .s_awaddr(ocl_cl_awaddr), .s_awvalid(ocl_cl_awvalid), .s_awready(cl_ocl_awready),
    .s_wdata(ocl_cl_wdata), .s_wstrb(ocl_cl_wstrb), .s_wvalid(ocl_cl_wvalid), .s_wready(cl_ocl_wready),
    .s_bresp(cl_ocl_bresp), .s_bvalid(cl_ocl_bvalid), .s_bready(ocl_cl_bready),
    .s_araddr(ocl_cl_araddr), .s_arvalid(ocl_cl_arvalid), .s_arready(cl_ocl_arready),
    .s_rdata(cl_ocl_rdata), .s_rresp(cl_ocl_rresp), .s_rvalid(cl_ocl_rvalid), .s_rready(ocl_cl_rready),
    .m_awaddr(ocl_awaddr), .m_awvalid(ocl_awvalid), .m_awready(ocl_awready),
    .m_wdata(ocl_wdata), .m_wstrb(ocl_wstrb), .m_wvalid(ocl_wvalid), .m_wready(ocl_wready),
    .m_bresp(ocl_bresp), .m_bvalid(ocl_bvalid), .m_bready(ocl_bready),
    .m_araddr(ocl_araddr), .m_arvalid(ocl_arvalid), .m_arready(ocl_arready),
    .m_rdata(ocl_rdata), .m_rresp(ocl_rresp), .m_rvalid(ocl_rvalid), .m_rready(ocl_rready),
    .c_req, .c_we, .c_addr, .c_wd, .c_rd);

  // ---------------------------------------------------------------- the exchange
  logic         m_awvalid, m_awready, m_wvalid, m_wready, m_wlast, m_bvalid, m_bready;
  logic         m_arvalid, m_arready, m_rvalid, m_rready, m_rlast;
  logic [15:0]  m_awid, m_arid, m_bid, m_rid;
  logic [63:0]  m_awaddr, m_araddr, m_wstrb;
  logic [7:0]   m_awlen, m_arlen;
  logic [2:0]   m_awsize, m_arsize;
  logic [1:0]   m_awburst, m_arburst, m_bresp, m_rresp;
  logic [511:0] m_wdata, m_rdata;
  fnxs_exchange #(.POS0(POS0)) exchange (.*);

  // ---------------------------------------------------------------- one slice per AXI channel
  exchange_skid #(.W(16 + 64 + 8 + 3 + 2)) aw (
    .clk, .rst, .s_valid(m_awvalid), .s_ready(m_awready), .s_data({m_awid, m_awaddr, m_awlen, m_awsize, m_awburst}),
    .m_valid(cl_sh_pcim_awvalid), .m_ready(sh_cl_pcim_awready),
    .m_data({cl_sh_pcim_awid, cl_sh_pcim_awaddr, cl_sh_pcim_awlen, cl_sh_pcim_awsize, cl_sh_pcim_awburst}));
  exchange_skid #(.W(512 + 64 + 1)) w (
    .clk, .rst, .s_valid(m_wvalid), .s_ready(m_wready), .s_data({m_wdata, m_wstrb, m_wlast}),
    .m_valid(cl_sh_pcim_wvalid), .m_ready(sh_cl_pcim_wready), .m_data({cl_sh_pcim_wdata, cl_sh_pcim_wstrb, cl_sh_pcim_wlast}));
  exchange_skid #(.W(16 + 2)) b (
    .clk, .rst, .s_valid(sh_cl_pcim_bvalid), .s_ready(cl_sh_pcim_bready), .s_data({sh_cl_pcim_bid, sh_cl_pcim_bresp}),
    .m_valid(m_bvalid), .m_ready(m_bready), .m_data({m_bid, m_bresp}));
  exchange_skid #(.W(16 + 64 + 8 + 3 + 2)) ar (
    .clk, .rst, .s_valid(m_arvalid), .s_ready(m_arready), .s_data({m_arid, m_araddr, m_arlen, m_arsize, m_arburst}),
    .m_valid(cl_sh_pcim_arvalid), .m_ready(sh_cl_pcim_arready),
    .m_data({cl_sh_pcim_arid, cl_sh_pcim_araddr, cl_sh_pcim_arlen, cl_sh_pcim_arsize, cl_sh_pcim_arburst}));
  exchange_skid #(.W(16 + 512 + 2 + 1)) r (
    .clk, .rst, .s_valid(sh_cl_pcim_rvalid), .s_ready(cl_sh_pcim_rready),
    .s_data({sh_cl_pcim_rid, sh_cl_pcim_rdata, sh_cl_pcim_rresp, sh_cl_pcim_rlast}),
    .m_valid(m_rvalid), .m_ready(m_rready), .m_data({m_rid, m_rdata, m_rresp, m_rlast}));

  // ---------------------------------------------------------------- signals the exchange does not have
  // AWS_Shell_ERRATA.md: lock, memory type, protection and QoS are not supported. cl_dram_hbm_dma.sv r. 278: awuser and aruser are
  // ignored by the shell. wid and wuser are not documented; 0 is our choice.
  assign cl_sh_pcim_awcache = '0; assign cl_sh_pcim_awlock = '0; assign cl_sh_pcim_awprot = '0; assign cl_sh_pcim_awqos = '0;
  assign cl_sh_pcim_arcache = '0; assign cl_sh_pcim_arlock = '0; assign cl_sh_pcim_arprot = '0; assign cl_sh_pcim_arqos = '0;
  assign cl_sh_pcim_awuser = '0; assign cl_sh_pcim_aruser = '0; assign cl_sh_pcim_wid = '0; assign cl_sh_pcim_wuser = '0;
endmodule
