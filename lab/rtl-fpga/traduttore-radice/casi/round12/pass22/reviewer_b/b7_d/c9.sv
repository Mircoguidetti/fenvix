module t(input clk, input [3:0] a, output logic [3:0] y,z); always_ff @(edge clk) y<=a; always_ff @(posedge clk iff a[0]) z<=a; endmodule
