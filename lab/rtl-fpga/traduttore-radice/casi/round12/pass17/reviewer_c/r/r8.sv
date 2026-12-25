module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; y = w[1]; n[1] = a; end assign z = n[1]; endmodule
