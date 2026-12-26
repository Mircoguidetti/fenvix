module top(input clk, input rst_n, input [7:0] a, output logic [7:0] y); wire r = ~rst_n; always_ff @(posedge clk or posedge r) if (r) y <= 8'h77; else y <= y ^ a; endmodule
