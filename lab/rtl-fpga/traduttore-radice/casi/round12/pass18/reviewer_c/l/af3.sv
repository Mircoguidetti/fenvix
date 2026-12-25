module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; y = w[1] ^ w[0]; end always_comb n[1] = b + a; endmodule
