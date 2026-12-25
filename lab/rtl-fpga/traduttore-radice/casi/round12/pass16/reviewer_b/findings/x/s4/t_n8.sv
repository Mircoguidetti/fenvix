module t_n8(input [7:0] v, input [1:0] i, output logic [7:0] y); logic [7:0] m [2]; always_comb begin m[0] = v; m[1] = ~v; if (i[0]) m[i[1]] = 5; y = m[0] + m[1]; end endmodule
