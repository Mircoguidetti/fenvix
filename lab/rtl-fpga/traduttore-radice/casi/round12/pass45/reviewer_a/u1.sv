module u1 #(parameter N = 4)(input clk, rst_n, input [N-1:0][3:0] k, input [N-1:0] v, input [3:0] r, output logic [15:0][11:0] q);
 logic [15:0][11:0] h [16], n [16];
 always_comb begin n = h; for (int i = 0; i < N; i++) if (v[i]) n[k[i]][i % 16] = n[k[i]][i % 16] + 1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= '{default:'0}; else h <= n;
 assign q = h[r];
endmodule
