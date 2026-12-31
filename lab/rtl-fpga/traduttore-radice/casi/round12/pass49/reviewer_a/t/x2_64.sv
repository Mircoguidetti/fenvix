module t(input clk, input [64-1:0] v, input [64-1:0][6:0] to, input [64-1:0][7:0] d, output logic [64*8-1:0] q);
 logic [64*8-1:0] m [2]; always_comb begin m[0] = '0; m[1] = '1; for (int i = 0; i < 64; i++) if (v[i]) begin m[0][(to[i] % 64)*8 +: 8] = m[0][(to[i] % 64)*8 +: 8] + d[i]; m[1][(to[i] % 64)*8 +: 8] = m[0][i*8 +: 8]; end end always_ff @(posedge clk) q <= m[0] ^ m[1]; endmodule
