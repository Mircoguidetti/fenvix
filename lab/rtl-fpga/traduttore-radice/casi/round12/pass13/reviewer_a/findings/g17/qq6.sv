module qq6(input clk, input t, input [7:0] a, output logic [7:0] y, c); always @(posedge t) y <= y + 1; always @(negedge t or posedge clk) if (clk) c <= y; else c <= a; endmodule
