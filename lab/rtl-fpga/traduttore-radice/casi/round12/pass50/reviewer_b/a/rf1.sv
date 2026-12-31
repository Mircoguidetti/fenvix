// register file 3r2w, bypass, x0 = 0, byte enables, wide lanes, clock-gate per word via latch
module icg(input c, e, te, output g); reg l; always @(c or e or te) if (!c) l = e | te; assign g = c & l; endmodule
module rf1 #(parameter W=32, A=3)(input clk, rst_n, te, input [2:0][A-1:0] ra, output [2:0][W-1:0] rd, input [1:0] we, input [1:0][A-1:0] wa, input [1:0][W-1:0] wd, input [1:0][W/8-1:0] be);
  localparam D = 1 << A; reg [W-1:0] r [D-1:0]; wire [D-1:0] en, gc; wire [W-1:0] nx [D-1:0];
  assign r[0] = 0;
  generate genvar i, b; for (i = 1; i < D; i++) begin : g
    wire h0 = we[0] && wa[0] == i, h1 = we[1] && wa[1] == i; assign en[i] = h0 | h1;
    icg u(.c(clk), .e(en[i]), .te(te), .g(gc[i]));
    for (b = 0; b < W/8; b++) begin : by assign nx[i][8*b +: 8] = h1 && be[1][b] ? wd[1][8*b +: 8] : h0 && be[0][b] ? wd[0][8*b +: 8] : r[i][8*b +: 8]; end
    always @(posedge gc[i] or negedge rst_n) if (!rst_n) r[i] <= 0; else r[i] <= nx[i];
  end endgenerate
  for (genvar p = 0; p < 3; p++) assign rd[p] = ra[p] == 0 ? 0 : en[ra[p]] ? nx[ra[p]] : r[ra[p]];
endmodule
