// s6 list with clk level & if
module t(input clk, input [7:0] a, output logic [7:0] g); always @(clk or a) if (clk) g = a; endmodule
