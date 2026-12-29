module t(input clk, input [15:0] a, b, c, d, e, input signed [15:0] x, z, w, input [7:0] k, output logic q);   always_ff @(posedge clk) q <= 32'(a) * 100 >= 32'(k) * b; endmodule
