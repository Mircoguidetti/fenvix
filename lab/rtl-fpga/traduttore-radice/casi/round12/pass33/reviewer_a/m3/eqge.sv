module t(input clk, input [31:0] a, b, c, input s, output logic y); always_ff @(posedge clk) y <= s && a == b && a >= c; endmodule
