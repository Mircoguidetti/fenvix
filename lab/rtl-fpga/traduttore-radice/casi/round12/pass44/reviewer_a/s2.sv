// crossbar 64x64 with rr arbiters and queues
module s2 #(parameter N=32, W=64)(input clk, rst_n, input [N-1:0] iv, input [N-1:0][$clog2(N)-1:0] dst, input [N-1:0][W-1:0] di, output logic [N-1:0] ird, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] dout, input [N-1:0] ordy);
 logic [N-1:0][N-1:0] req, gnt; logic [N-1:0][$clog2(N)-1:0] ptr, pn; logic [N-1:0][W-1:0] dn;
 always_comb begin req='0; gnt='0; pn=ptr; dn='0; ird='0;
  for (int i=0;i<N;i++) if (iv[i]) req[dst[i]][i]=1;
  for (int o=0;o<N;o++) begin logic f; f=0;
   for (int k=0;k<N;k++) begin automatic int idx = (32'(ptr[o])+k)%N; if (!f && req[o][idx] && ordy[o]) begin f=1; gnt[o][idx]=1; pn[o]=($clog2(N))'(idx+1); end end
   for (int i=0;i<N;i++) begin if (gnt[o][i]) begin dn[o] |= di[i]; ird[i]=1; end end end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ptr<='0; ov<='0; dout<='0; end else begin ptr<=pn; for (int o=0;o<N;o++) begin ov[o]<=|gnt[o]; if (|gnt[o]) dout[o]<=dn[o]; end end
endmodule
