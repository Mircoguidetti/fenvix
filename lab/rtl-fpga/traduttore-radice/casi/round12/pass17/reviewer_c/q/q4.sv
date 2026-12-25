module t(input [7:0] a, output logic [7:0] y); logic [7:0] s [2][2]; always_comb begin s[0] = '{a, ~a}; s[1][0] = s[0][0] + s[0][1]; s[1][1] = s[0][1]; y = s[1][0] ^ s[1][1]; end endmodule
