module t(input clk, input [64-1:0] v, input [64-1:0][6-1:0] to, input [64-1:0][15:0] d, input b, output logic [64*16-1:0] q);
 logic [64*16-1:0] m [2]; always_ff @(posedge clk) for (int i = 0; i < 64; i++) if (v[i]) m[b][to[i]*16 +: 16] <= d[i]; assign q = m[~b]; endmodule
