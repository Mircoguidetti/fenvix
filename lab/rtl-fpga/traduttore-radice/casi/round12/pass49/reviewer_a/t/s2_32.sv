module t(input clk, input [32-1:0] v, input [32-1:0][5-1:0] to, input [32-1:0][15:0] d, output logic [32*16-1:0] q);
 logic [32*16-1:0] m [2]; always_comb begin m[0] = '0; for (int i = 0; i < 32; i++) if (v[i]) m[0][to[i]*16 +: 16] = m[0][to[i]*16 +: 16] + d[i]; m[1] = m[0]; end always_ff @(posedge clk) q <= m[1]; endmodule
