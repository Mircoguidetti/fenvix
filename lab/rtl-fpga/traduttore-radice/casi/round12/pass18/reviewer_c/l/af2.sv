module t(input clk, input [3:0] a, b, output logic y); logic [3:0] n [2]; always_comb begin n[0] = a; y = b[3:0] inside {n}; end assign n[1] = b ^ 3; endmodule
