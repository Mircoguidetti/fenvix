module t(input clk, input [3:0] a, output logic [3:0] y); logic q; always @(posedge clk) q <= a[0]; wire pulse = clk & q; always @(negedge pulse) y <= y + a; endmodule
