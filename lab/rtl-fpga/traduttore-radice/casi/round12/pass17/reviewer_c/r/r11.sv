module t(input [3:0] a, b, input i, output logic y, output logic [3:0] z); logic [3:0] n [2]; always_comb begin y = a inside {n}; n[0] = b; n[1] = a ^ 1; end assign z = n[1]; endmodule
