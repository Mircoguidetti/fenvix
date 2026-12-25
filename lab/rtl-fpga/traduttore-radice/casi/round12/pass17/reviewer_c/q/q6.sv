module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4], q [4]; always_comb begin s[0:1] = '{a, ~a}; s[2] = s[0]; s[3] = s[1]; y = s[i]; end endmodule
