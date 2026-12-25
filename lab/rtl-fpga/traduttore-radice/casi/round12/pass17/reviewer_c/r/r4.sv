module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0][1:0] = a; n[0][3:2] = b; y = n[i]; n[1] = a; end assign z = n[1]; endmodule
