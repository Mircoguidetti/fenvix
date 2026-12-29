module t(input clk, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk) y <= a; always_ff @(posedge clk) if (y == 3) $finish; endmodule
