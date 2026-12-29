module t(input clk, input [3:0] a, output logic [3:0] y, z); logic [3:0] t1; always @(posedge clk) t1 = a; always @(posedge clk) y <= t1; always @(posedge clk) z = t1 + 1; endmodule
