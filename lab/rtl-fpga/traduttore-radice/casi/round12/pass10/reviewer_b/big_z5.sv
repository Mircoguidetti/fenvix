module z5 #(parameter N=128)(input clk, input [N-1:0] a, b, output logic [N:0] s); // prefix adder with arrays of levels
 localparam L=$clog2(N); logic [N-1:0] g [L+1], p [L+1]; always_comb begin g[0]=a&b; p[0]=a^b; for (int l=0;l<L;l++) for (int i=0;i<N;i++) if (i>=(1<<l)) begin g[l+1][i]=g[l][i]|(p[l][i]&g[l][i-(1<<l)]); p[l+1][i]=p[l][i]&p[l][i-(1<<l)]; end else begin g[l+1][i]=g[l][i]; p[l+1][i]=p[l][i]; end end
 always_ff @(posedge clk) s <= {1'b0,p[0]} ^ {g[L],1'b0}; endmodule
