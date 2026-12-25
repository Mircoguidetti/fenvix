module t(input clk, input [7:0] a, output logic [15:0] q); always_ff @(posedge clk) q <= 16'(signed'(a)) + 4'(a) - 12'(signed'(a[3:0])); endmodule
