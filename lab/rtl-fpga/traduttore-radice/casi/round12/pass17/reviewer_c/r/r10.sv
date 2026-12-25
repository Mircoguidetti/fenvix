module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin y = 0; foreach (n[k]) y = y ^ n[k]; n[0] = b; n[1] = a; end assign z = n[1]; endmodule
