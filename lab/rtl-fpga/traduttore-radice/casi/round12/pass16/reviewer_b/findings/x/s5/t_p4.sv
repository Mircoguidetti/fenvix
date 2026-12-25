module t_p4(input [15:0] v, input [1:0] s, output [3:0] y); logic [3:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = v[i*4 +: 4]; assign y = m[s]; endmodule
