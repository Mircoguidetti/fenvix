module bf(input i, output logic o); always_comb o = i; endmodule
module t(input clk, input rst_n, input a, input [3:0] x, output logic [3:0] q);
  wire ck; bf u(clk, ck); wire r; bf v(rst_n, r);
  always_ff @(posedge ck or negedge r) if (!r) q <= 4'd5; else if (a) q <= x;
endmodule
