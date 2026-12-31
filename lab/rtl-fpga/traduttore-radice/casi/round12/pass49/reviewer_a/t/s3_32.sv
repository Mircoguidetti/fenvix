module t(input clk, input [32-1:0] v, input [32-1:0][5-1:0] to, input [32-1:0][15:0] d, output logic [32*16-1:0] q);
 logic [32*16-1:0] st [3]; always_ff @(posedge clk) begin for (int s = 0; s < 2; s++) for (int i = 0; i < 32; i++) if (v[i]) st[s+1][to[i]*16 +: 16] <= st[s][i*16 +: 16] + 16'(i); st[0] <= d; end assign q = st[2]; endmodule
