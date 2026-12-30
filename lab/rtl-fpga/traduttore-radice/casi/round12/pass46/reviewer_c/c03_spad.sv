interface mem_if #(parameter AW = 9, DW = 256) (input logic clk);
  logic req, we, gnt, rvalid; logic [AW-1:0] addr; logic [DW/8-1:0] be; logic [DW-1:0] wdata, rdata;
  modport mst (input clk, gnt, rvalid, rdata, output req, we, addr, be, wdata);
  modport slv (input clk, req, we, addr, be, wdata, output gnt, rvalid, rdata);
endinterface
module bank #(parameter AW = 7, DW = 256) (input logic clk, ce, we, input logic [AW-1:0] a, input logic [DW/8-1:0] be, input logic [DW-1:0] d, output logic [DW-1:0] q);
  logic [DW-1:0] mem [1 << AW];
  always_ff @(posedge clk) if (ce) begin
    if (we) begin for (int i = 0; i < DW/8; i++) if (be[i]) mem[a][8*i +: 8] <= d[8*i +: 8]; end
    else q <= mem[a];
  end
endmodule
module spad #(parameter NB = 4, AW = 9, DW = 256) (input logic rst_n, mem_if.slv p [2]);
  localparam BB = $clog2(NB);
  logic [NB-1:0] ce, we; logic [AW-BB-1:0] a [NB]; logic [DW-1:0] d [NB], q [NB]; logic [DW/8-1:0] be [NB];
  logic [1:0] req, w, g; logic [AW-1:0] ad [2]; logic [DW-1:0] wd [2]; logic [DW/8-1:0] b [2]; logic last;
  logic [BB-1:0] sel [2]; logic [1:0] rv;
  for (genvar i = 0; i < 2; i++) begin : gp
    assign req[i] = p[i].req; assign w[i] = p[i].we; assign ad[i] = p[i].addr; assign wd[i] = p[i].wdata; assign b[i] = p[i].be;
    assign p[i].gnt = g[i]; assign p[i].rvalid = rv[i]; assign p[i].rdata = q[sel[i]];
    always_ff @(posedge p[i].clk or negedge rst_n) if (!rst_n) begin rv[i] <= 0; sel[i] <= 0; end else begin rv[i] <= g[i] & ~w[i]; if (g[i]) sel[i] <= ad[i][BB-1:0]; end
  end
  always_comb begin
    g = req; if (&req && ad[0][BB-1:0] == ad[1][BB-1:0]) g = last ? 2'b01 : 2'b10;
    ce = '0; we = '0;
    for (int k = 0; k < NB; k++) begin a[k] = '0; d[k] = '0; be[k] = '0; end
    for (int i = 0; i < 2; i++) if (g[i]) begin ce[ad[i][BB-1:0]] = 1; we[ad[i][BB-1:0]] = w[i]; a[ad[i][BB-1:0]] = ad[i][AW-1:BB]; d[ad[i][BB-1:0]] = wd[i]; be[ad[i][BB-1:0]] = b[i]; end
  end
  always_ff @(posedge p[0].clk or negedge rst_n) if (!rst_n) last <= 0; else if (&req) last <= g[1];
  for (genvar k = 0; k < NB; k++) begin : gb bank #(.AW(AW-BB), .DW(DW)) u (.clk(p[0].clk), .ce(ce[k]), .we(we[k]), .a(a[k]), .be(be[k]), .d(d[k]), .q(q[k])); end
endmodule
module c03 (input logic clk, rst_n, input logic [1:0] req, we, input logic [8:0] a0, a1, input logic [31:0] be0, be1, input logic [255:0] d0, d1, output logic [1:0] gnt, rv, output logic [255:0] q0, q1);
  mem_if m [2] (.clk); spad u (.rst_n, .p(m));
  assign m[0].req = req[0], m[1].req = req[1], m[0].we = we[0], m[1].we = we[1], m[0].addr = a0, m[1].addr = a1, m[0].be = be0, m[1].be = be1, m[0].wdata = d0, m[1].wdata = d1;
  assign gnt = {m[1].gnt, m[0].gnt}, rv = {m[1].rvalid, m[0].rvalid}, q0 = m[0].rdata, q1 = m[1].rdata;
endmodule
