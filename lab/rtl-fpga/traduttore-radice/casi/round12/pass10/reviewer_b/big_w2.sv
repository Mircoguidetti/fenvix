module w2 #(parameter N=16, W=32)(input clk, input [W-1:0] a [N], input [N-1:0] s, output logic [W-1:0] o [N], output logic [N-1:0] p [W]); // bit slices with a loop, from a register
 logic [W-1:0] q [N]; always_ff @(posedge clk) q<=a; always_comb for (int i=0;i<N;i++) for (int b=0;b<W;b++) begin o[i][b] = s[i] ? q[i][W-1-b] : q[i][b]; p[b][i] = q[i][b]; end endmodule
