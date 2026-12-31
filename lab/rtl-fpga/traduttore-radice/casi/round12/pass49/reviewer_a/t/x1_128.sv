module t(input clk, input [128-1:0] v, input [128-1:0][6:0] to, input [128-1:0][7:0] d, output logic [128*8-1:0] q);
 logic [128*8-1:0] m [3]; always_ff @(posedge clk) begin for (int i = 0; i < 128; i++) begin if (v[i]) m[0][(to[i] % 128)*8 +: 8] <= d[i]; if (v[i] && d[i][0]) m[1][(to[i] % 128)*8 +: 8] <= m[0][i*8 +: 8]; end m[2] <= m[1]; end assign q = m[2]; endmodule
