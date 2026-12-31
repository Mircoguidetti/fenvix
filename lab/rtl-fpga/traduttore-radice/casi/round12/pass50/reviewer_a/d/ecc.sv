module t #(parameter K=256, R=9)(input clk, input [K-1:0] d, input [K+R:0] e, output logic [K-1:0] q, output logic ce, ue);
 function automatic logic [K+R:0] enc(input logic [K-1:0] d); logic [K+R:0] c; int j; j=0; c='0; for (int i=1;i<=K+R;i++) if ((i & (i-1))!=0) begin c[i]=d[j]; j++; end
  for (int r=0;r<R;r++) for (int i=1;i<=K+R;i++) if (i[r] && i!=(1<<r)) c[1<<r] ^= c[i]; c[0]=^c[K+R:1]; return c; endfunction
 logic [K+R:0] c, x; logic [R-1:0] s; logic pa;
 always_ff @(posedge clk) c <= enc(d) ^ e;
 always_comb begin int j; s='0; for (int i=1;i<=K+R;i++) if (c[i]) s ^= R'(i); pa=^c; x=c; if (pa && s<=K+R) x[s] = ~x[s]; j=0; q='0; for (int i=1;i<=K+R;i++) if ((i & (i-1))!=0) begin q[j]=x[i]; j++; end ce=pa; ue=~pa & |s; end
endmodule
