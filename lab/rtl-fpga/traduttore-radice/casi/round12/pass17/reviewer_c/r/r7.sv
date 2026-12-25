module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0] = a; if (i) n[0] = b; y = n[1] + n[0]; n[1] = a; end assign z = n[1]; endmodule
