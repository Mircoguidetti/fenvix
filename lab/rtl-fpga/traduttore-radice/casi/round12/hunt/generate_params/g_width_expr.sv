module g_width_expr(input clk, input [9:0] a, output [7:0] o); localparam A = 3, B = 4'd12 + 4'd6, C = (5 > 3) ? A : 9, D = $clog2(33), E = {2'b10, 2'b01}; localparam signed [3:0] F = 4'd9; localparam G = F + 0;
  assign o = a[C +: 2] + 8'(B) + 8'(D) + 8'(E) + 8'(G >>> 1); endmodule
