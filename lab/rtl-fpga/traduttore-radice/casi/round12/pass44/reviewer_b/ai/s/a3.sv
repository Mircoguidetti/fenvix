module a3 #(parameter N=4)(input clk, rst, input [N-1:0] req, input [N-1:0][$clog2(N)-1:0] dst, input [N-1:0][31:0] d, output logic [N-1:0][31:0] q, output logic [N-1:0] v, output logic [N-1:0] gnt);
 // crossbar with round robin
 logic [N-1:0][$clog2(N)-1:0] ptr; logic [N-1:0][N-1:0] g; logic [N-1:0] any;
 always_comb begin g='0; any='0; gnt='0;
  for (int o=0;o<N;o++) begin
   for (int i=0;i<N;i++) begin automatic int s = (32'(ptr[o])+i)%N; if (!any[o] && req[s] && dst[s]==o) begin any[o]=1; g[o][s]=1; end end
   gnt |= g[o];
  end end
 always_ff @(posedge clk) if (rst) begin ptr<='0; v<='0; end else for (int o=0;o<N;o++) begin v[o]<=any[o]; for (int i=0;i<N;i++) if (g[o][i]) begin q[o]<=d[i]; ptr[o]<=$clog2(N)'(i+1); end end
endmodule
