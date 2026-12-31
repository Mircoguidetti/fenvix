module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q, output [1:0] x); logic [1:0] ww = 2'b11; always_comb ww = a; wire w = ww[1];
 always_ff @(negedge w) q <= q + d; assign x = 0;
endmodule
