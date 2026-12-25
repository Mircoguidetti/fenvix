module t_n7(input [7:0] v, input [2:0] i, output logic [7:0] y); logic [7:0] m [8]; always_comb begin m = '{default: '0}; m[i] = v; y = m[3] ^ m[i]; end endmodule
