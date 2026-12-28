module t(input clk, input [31:0] a, output logic hit); always_ff @(posedge clk) hit <= a % 1000 == 999; endmodule
