module top(input clk, input [7:0] a, output logic [7:0] y, z); always_ff @(negedge clk) y <= a; always_ff @(posedge clk) z <= y; endmodule
