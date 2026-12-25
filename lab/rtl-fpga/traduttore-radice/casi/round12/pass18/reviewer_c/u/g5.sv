module t(input clk, input [3:0] a, b, input s, output logic [3:0] z); logic [3:0] n [2]; always_comb begin n[0] = a; if (s) n[0] = b; z = n[1] ^ n[0]; n[1] = a; end endmodule
