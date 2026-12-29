module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; wire en = c[0]; wire g = clk & en; always @(posedge clk) c <= a; always @(posedge g) y <= y + 1; endmodule
