module t_k1(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] n; always @* n <= a + y; always @(n) y = y ^ n; endmodule
