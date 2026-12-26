module t_cast5(input clk, input [3:0] a, b, output logic [7:0] o, p); always_comb begin o = 5'(a + b); p = 8'(a * b) + {a + b} + 8'(-a); end endmodule
