module x3 #(parameter N=32)(input clk, rst, input [N-1:0] req, output logic [N-1:0] gnt); // same with next state in logic
 logic [N-1:0] m [N], n [N]; logic [N-1:0] g; always_comb for (int i=0;i<N;i++) begin g[i]=req[i]; for (int j=0;j<N;j++) if (j!=i && req[j] && m[j][i]) g[i]=1'b0; end assign gnt=g;
 always_comb begin n=m; for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (g[i]) n[i][j]=1'b0; else if (g[j]) n[i][j]=1'b1; end always_ff @(posedge clk) if (rst) for (int i=0;i<N;i++) for (int j=0;j<N;j++) m[i][j]<= i<j; else m<=n; endmodule
