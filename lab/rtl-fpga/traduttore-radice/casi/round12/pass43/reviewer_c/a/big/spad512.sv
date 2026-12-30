interface mem_if #(parameter int AW = 8, DW = 512) (input logic clk);
  logic req, we, gnt, rvalid;
  logic [AW-1:0] addr;
  logic [DW-1:0] wdata, rdata;
  logic [DW/8-1:0] be;
  modport host (output req, we, addr, wdata, be, input gnt, rvalid, rdata, clk);
  modport mem  (input  req, we, addr, wdata, be, clk, output gnt, rvalid, rdata);
endinterface
module sram_be #(parameter int DEPTH = 64, DW = 512) (
  input logic clk, cs, we, input logic [$clog2(DEPTH)-1:0] a, input logic [DW-1:0] d, input logic [DW/8-1:0] be, output logic [DW-1:0] q);
  logic [DW-1:0] mem [DEPTH];
  always_ff @(posedge clk) begin
    if (cs) begin
      if (we) begin
        for (int b = 0; b < DW/8; b++) if (be[b]) mem[a][8*b +: 8] <= d[8*b +: 8];
      end else q <= mem[a];
    end
  end
endmodule
module spad_banks #(parameter int NP = 3, BANKS = 4, AW = 8, DW = 512) (input logic clk, rst_n, mem_if.mem p [NP]);
  localparam int BW = $clog2(BANKS);
  logic [NP-1:0] req, we, gnt, rv;
  logic [NP-1:0][AW-1:0] addr; logic [NP-1:0][DW-1:0] wd; logic [NP-1:0][DW/8-1:0] be;
  logic [NP-1:0][BW-1:0] sel_q;
  logic [BANKS-1:0][DW-1:0] bq;
  logic [BANKS-1:0][NP-1:0] bgnt;
  for (genvar i = 0; i < NP; i++) begin : g_p
    assign req[i] = p[i].req; assign we[i] = p[i].we; assign addr[i] = p[i].addr; assign wd[i] = p[i].wdata; assign be[i] = p[i].be;
    assign p[i].gnt = gnt[i]; assign p[i].rvalid = rv[i]; assign p[i].rdata = bq[sel_q[i]];
    always_comb begin gnt[i] = 1'b0; for (int b = 0; b < BANKS; b++) gnt[i] |= bgnt[b][i]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv[i] <= 0; sel_q[i] <= '0; end
      else begin rv[i] <= gnt[i] && !we[i]; if (gnt[i]) sel_q[i] <= addr[i][BW-1:0]; end
  end
  for (genvar b = 0; b < BANKS; b++) begin : g_b
    logic [$clog2(NP)-1:0] rr_q, win; logic any;
    always_comb begin
      win = '0; any = 0; bgnt[b] = '0;
      for (int k = NP-1; k >= 0; k--) begin
        automatic int unsigned j = (32'(rr_q) + k) % NP;
        if (req[j] && addr[j][BW-1:0] == BW'(b)) begin win = $clog2(NP)'(j); any = 1; end
      end
      if (any) bgnt[b][win] = 1'b1;
    end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) rr_q <= '0; else if (any) rr_q <= (win == NP-1) ? '0 : win + 1'b1;
    sram_be #(.DEPTH(2**(AW-BW)), .DW(DW)) u (.clk, .cs(any), .we(we[win]), .a(addr[win][AW-1:BW]), .d(wd[win]), .be(be[win]), .q(bq[b]));
  end
endmodule
module spad_top #(parameter int NP = 3) (input logic clk, rst_n,
  input logic [NP-1:0] req, we, input logic [NP-1:0][7:0] addr, input logic [NP-1:0][511:0] wdata, input logic [NP-1:0][63:0] be,
  output logic [NP-1:0] gnt, rvalid, output logic [NP-1:0][511:0] rdata);
  mem_if #(.AW(8), .DW(512)) m [NP] (.clk(clk));
  for (genvar i = 0; i < NP; i++) begin : g
    assign m[i].req = req[i], m[i].we = we[i], m[i].addr = addr[i], m[i].wdata = wdata[i], m[i].be = be[i];
    assign gnt[i] = m[i].gnt, rvalid[i] = m[i].rvalid, rdata[i] = m[i].rdata;
  end
  spad_banks #(.NP(NP)) u (.clk, .rst_n, .p(m));
endmodule
