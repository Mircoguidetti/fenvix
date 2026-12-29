module t(input clk, input [2:0] a, b, input s, output logic [0:7] v); always_ff @(posedge clk) v[~a] <= s; endmodule
