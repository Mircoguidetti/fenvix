module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4], q [4]; always_comb begin s = '{default: 0}; s[i] = a; q = s; y = q[0] ^ q[2] ^ s[3]; end endmodule
