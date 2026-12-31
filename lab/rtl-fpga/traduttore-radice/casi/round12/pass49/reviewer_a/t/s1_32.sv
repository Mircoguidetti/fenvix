module t(input clk, input [32-1:0] v, input [32-1:0][5-1:0] to, input [32-1:0][15:0] d, input b, output logic [32*16-1:0] q);
 logic [32*16-1:0] m [2]; always_ff @(posedge clk) for (int i = 0; i < 32; i++) if (v[i]) m[b][to[i]*16 +: 16] <= d[i]; assign q = m[~b]; endmodule
