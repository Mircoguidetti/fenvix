module x2a #(parameter N=32)(input clk, rst, input [N-1:0] req, output logic [N-1:0] gnt); // LRU matrix arbiter
 logic [N-1:0] m [N]; logic [N-1:0] g; always_comb for (int i=0;i<N;i++) begin g[i]=req[i]; for (int j=0;j<N;j++) if (j!=i && req[j] && m[j][i]) g[i]=1'b0; end assign gnt=g;
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (rst) m[i][j] <= i<j; else if (g[i]) m[i][j]<=1'b0; else if (g[j]) m[i][j]<=1'b1; endmodule
