module t #(parameter N=64)(input clk, input [N-1:0][15:0] a, b, output logic [N-1:0][15:0] y);
 function automatic [15:0] add(input [15:0] x, z); logic [15:0] g, l; logic [4:0] d; logic [13:0] m, n; logic [14:0] s; logic [4:0] e; if (x[14:0]>=z[14:0]) begin g=x; l=z; end else begin g=z; l=x; end
  d=g[14:10]-l[14:10]; m={|g[14:10],g[9:0],3'b0}; n={|l[14:10],l[9:0],3'b0}; n = d>13?0:n>>d; s = g[15]^l[15] ? m-n : m+n; e=g[14:10];
  if (s==0) return 0; if (s[14]) begin s>>=1; e++; end else for (int i=0;i<13;i++) if (!s[13] && e>1) begin s<<=1; e--; end if (&e) return {g[15],5'h1f,10'h0}; return {g[15],s[13]?e:5'd0,s[12:3]}; endfunction
 always_ff @(posedge clk) for (int i=0;i<N;i++) y[i]<=add(a[i],b[i]); endmodule
