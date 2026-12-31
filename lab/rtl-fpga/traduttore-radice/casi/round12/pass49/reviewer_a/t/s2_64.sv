module t(input clk, input [64-1:0] v, input [64-1:0][6-1:0] to, input [64-1:0][15:0] d, output logic [64*16-1:0] q);
 logic [64*16-1:0] m [2]; always_comb begin m[0] = '0; for (int i = 0; i < 64; i++) if (v[i]) m[0][to[i]*16 +: 16] = m[0][to[i]*16 +: 16] + d[i]; m[1] = m[0]; end always_ff @(posedge clk) q <= m[1]; endmodule
