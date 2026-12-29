module t(input clk, input [2:0] a, b, input [3:0] s, output logic [0:7][3:0] v); always_ff @(posedge clk) v[a+b] <= s; endmodule
