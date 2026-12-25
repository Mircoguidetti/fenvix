module t_n3(input [15:0] v, input [1:0] s, output logic [3:0] y); logic [3:0] m [4]; always_comb begin {m[3], m[2], m[1], m[0]} = v; y = m[s]; end endmodule
