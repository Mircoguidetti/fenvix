module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q, output [1:0] x); logic m [2] = '{1'b1, 1'b1}; always_comb begin m[0] = a[0]; m[1] = b; end wire w = m[0];
 wire v = w | b; always_ff @(posedge clk or negedge v) if (!v) q <= 7; else q <= q + d; assign x = 0;
endmodule
