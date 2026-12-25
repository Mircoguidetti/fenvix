module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] m[8]); always_ff @(posedge clk) m[a+1][3:0] <= d[3:0]; endmodule
