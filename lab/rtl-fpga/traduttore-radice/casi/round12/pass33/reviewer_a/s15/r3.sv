module t(input clk, input r, input [3:0] a, output logic [3:0] y, z); always @* if (r) y = 0; else if (clk) y = a; always_ff @(negedge clk) z <= y; endmodule
