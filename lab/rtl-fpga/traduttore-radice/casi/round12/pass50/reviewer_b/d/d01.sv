// AXI-lite slave to APB bridge
module d01(input logic clk, rst_n, input logic awvalid, wvalid, bready, arvalid, rready, input logic [11:0] awaddr, araddr, input logic [31:0] wdata, input logic [3:0] wstrb, output logic awready, wready, bvalid, arready, rvalid, output logic [1:0] bresp, rresp, output logic [31:0] rdata,
  output logic psel, penable, pwrite, output logic [11:0] paddr, output logic [31:0] pwdata, output logic [3:0] pstrb, input logic pready, pslverr, input logic [31:0] prdata);
  typedef enum logic [2:0] {IDLE, SETUP, ACCESS, BRESP, RRESP} st_e; st_e st, nx; logic have_aw, have_w, pri; logic [11:0] awq; logic [31:0] wq; logic [3:0] sq;
  wire gw = have_aw & have_w, gr = arvalid; wire takew = gw & (~gr | pri);
  always_comb begin nx = st; unique case (st) IDLE: if (gw | gr) nx = SETUP; SETUP: nx = ACCESS; ACCESS: if (pready) nx = pwrite ? BRESP : RRESP; BRESP: if (bready) nx = IDLE; RRESP: if (rready) nx = IDLE; default: nx = IDLE; endcase end
  assign awready = ~have_aw, wready = ~have_w, arready = st == IDLE && gr && !takew, psel = st inside {SETUP, ACCESS}, penable = st == ACCESS, bvalid = st == BRESP, rvalid = st == RRESP;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; {have_aw, have_w, pri} <= '0; paddr <= '0; pwrite <= 0; bresp <= 0; rresp <= 0; end
    else begin st <= nx; if (awvalid && awready) begin have_aw <= 1; awq <= awaddr; end if (wvalid && wready) begin have_w <= 1; wq <= wdata; sq <= wstrb; end
      if (st == IDLE && nx == SETUP) begin pwrite <= takew; paddr <= takew ? awq : araddr; pwdata <= wq; pstrb <= takew ? sq : 4'h0; pri <= ~takew; if (takew) {have_aw, have_w} <= 2'b00; end
      if (st == ACCESS && pready) begin if (pwrite) bresp <= {pslverr, 1'b0}; else begin rresp <= {pslverr, 1'b0}; rdata <= prdata; end end end
endmodule
