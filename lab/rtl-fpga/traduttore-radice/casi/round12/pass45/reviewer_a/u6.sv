module u6 #(parameter N = 32)(input clk, input [N-1:0][31:0] a, b, output logic [N-1:0][31:0] y);
 // 3:2 compressor rows + prefix adder per lane written bit by bit in array of wide rows
 logic [N-1:0][31:0] g [6], p [6];
 always_comb begin g[0] = a & b; p[0] = a ^ b; for (int l = 0; l < 5; l++) for (int n = 0; n < N; n++) for (int i = 0; i < 32; i++) if (i >= (1 << l)) begin g[l+1][n][i] = g[l][n][i] | p[l][n][i] & g[l][n][i-(1<<l)]; p[l+1][n][i] = p[l][n][i] & p[l][n][i-(1<<l)]; end else begin g[l+1][n][i] = g[l][n][i]; p[l+1][n][i] = p[l][n][i]; end end
 always_ff @(posedge clk) for (int n = 0; n < N; n++) y[n] <= p[0][n] ^ {g[5][n][30:0], 1'b0};
endmodule
