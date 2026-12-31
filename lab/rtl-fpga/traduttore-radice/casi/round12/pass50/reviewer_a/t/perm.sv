module t #(parameter N=128)(input clk, input [N-1:0][6:0] ix, input [N-1:0][7:0] d, input [N-1:0] m, output logic [N-1:0][7:0] g, s);
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) g[i] <= m[i]?d[ix[i]]:g[i]; for (int i=0;i<N;i++) if (m[i]) s[ix[i]]<=d[i]; end endmodule
