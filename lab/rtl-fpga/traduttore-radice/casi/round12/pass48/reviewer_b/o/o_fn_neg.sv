module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q, output [1:0] x); function logic f(input logic x); f = x; endfunction logic w = f(1'b1); always_comb w = a[0];
 always_ff @(negedge w) q <= q + d; assign x = 0;
endmodule
