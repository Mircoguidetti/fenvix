// s5 list with clk
module t(input clk, input [7:0] a, output logic [7:0] g); always @(clk) g = a; endmodule
