module p_mul(input clk, input [63:0] a, b, output logic [127:0] p, output logic [6:0] n, output logic [10:0] c, input [1023:0] v, output logic [63:0][63:0] tr, input [63:0][63:0] mt);
 always_comb begin p = 0; for (int i = 0; i < 64; i++) if (b[i]) p = p + ({64'd0, a} << i); end
 always_comb begin n = 64; for (int i = 0; i < 64; i++) if (a[i]) n = 7'(63 - i); c = 0; for (int i = 0; i < 1024; i++) c = c + 11'(v[i]); end
 always_ff @(posedge clk) for (int i = 0; i < 64; i++) for (int j = 0; j < 64; j++) tr[i][j] <= mt[j][i];
endmodule
