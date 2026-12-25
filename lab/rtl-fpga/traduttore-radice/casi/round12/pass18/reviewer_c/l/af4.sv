module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2]; always_comb begin n[0] = a; y = n[1]; end assign n[1] = b; endmodule
