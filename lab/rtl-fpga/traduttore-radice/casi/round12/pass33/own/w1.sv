module t(input clk, input [3:0] a, input s, output logic [0:15] v); always_ff @(posedge clk) v[a+1] <= s; endmodule
