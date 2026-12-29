module t(input clk, input [3:0] a, output logic [3:0] y); logic e; always @(negedge clk) e = a[0]; wire g = clk && e; always @(posedge g) y <= a; endmodule
