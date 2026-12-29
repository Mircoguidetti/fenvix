module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) for (int i = 0; i < 8; i++) o[3'(i)] <= d[7 - i]; endmodule
