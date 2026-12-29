module p4 #(parameter N=256,W=64)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output logic [8:0] c); logic [W-1:0] m [N+1];
 always_ff @(posedge clk) if (rst) c<=0; else begin for (int i=0;i<N;i++) if (pop && c!=0) begin if (push && c==i+1) m[i]<=d; else m[i]<=m[i+1]; end else if (push && c==i) m[i]<=d; c<=c+(push&&(c!=N||pop))-(pop&&c!=0); end assign q=m[0]; endmodule
