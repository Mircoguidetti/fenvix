module top(input clk, input rst_n, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= a; else y <= y + a; endmodule
