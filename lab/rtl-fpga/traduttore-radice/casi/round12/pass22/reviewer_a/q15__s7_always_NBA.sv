// s7 always @* NBA
module t(input clk, input [7:0] a, output logic [7:0] g, h); always @* g <= a; always @* h = g + 1; endmodule
