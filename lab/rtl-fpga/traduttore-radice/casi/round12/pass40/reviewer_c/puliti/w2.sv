// crossbar with N masters and N slaves, round robin for each slave, data 64 bit, registered
module w2 #(parameter int N=16, L=$clog2(N)) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][L-1:0] d, input logic [N-1:0][63:0] x, output logic [N-1:0] r, output logic [N-1:0] ov, output logic [N-1:0][63:0] o); logic [N-1:0][N-1:0] g; logic [N-1:0][L-1:0] p;
 always_comb for (int s=0;s<N;s++) begin automatic logic f=0; g[s]='0; for (int k=0;k<N;k++) begin automatic logic [L-1:0] m = p[s]+L'(k); if (!f && v[m] && d[m]==L'(s)) begin g[s][m]=1; f=1; end end end
 always_comb begin r='0; for (int s=0;s<N;s++) r|=g[s]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p<='0; ov<='0; o<='0; end else for (int s=0;s<N;s++) begin ov[s]<=|g[s]; for (int m=0;m<N;m++) if (g[s][m]) begin o[s]<=x[m]; p[s]<=L'(m+1); end end endmodule
