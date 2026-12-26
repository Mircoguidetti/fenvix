module top(input clk, input [7:0] a, output logic [7:0] y); always_ff @(edge clk) y <= y + a; endmodule
