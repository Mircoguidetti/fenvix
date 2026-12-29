module t(input clk, input [3:0] d, output logic [3:0] q); initial q = $urandom_range(3, 3); always_ff @(posedge clk) q <= d + q; endmodule
