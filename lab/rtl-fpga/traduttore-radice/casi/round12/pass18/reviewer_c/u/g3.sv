module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; n[0] = b; w[0] = n[1]; w[1] = n[0]; n[1] = a; end assign z = w[0] ^ w[1]; endmodule
