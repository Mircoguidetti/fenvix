module s(input clk, input a, output logic [3:0] n); wire w = a & clk; always @(w) n = n + 1; endmodule
module t(input clk, input a, output [3:0] n, m); s u(clk, a, n); s v(clk, 1'b0, m); endmodule
