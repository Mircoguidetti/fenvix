module lane #(parameter int LANE = 0) (input clk, input [15:0] cfg, input [7:0] d, output reg [7:0] q);
  always_ff @(posedge clk) if (cfg[LANE*8 +: 8] == 8'h01) q <= d; else q <= q + d;
endmodule
module t(input clk, input [7:0] d, output [7:0] q0, q1, q2);
  lane #(0) a(clk, 16'h0100, d, q0); lane #(1) b(clk, 16'h0100, d, q1); lane #(2) c(clk, 16'h0100, d, q2);
endmodule
