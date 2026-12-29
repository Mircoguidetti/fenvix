module t(input clk, input [3:0] a, b, input s, output logic [15:0] v); always_ff @(posedge clk) v[a+b] <= s; endmodule
