module a7 #(parameter N=4)(input clk, rst, push, pop, input [7:0] tag, look, input [31:0] d, output logic hit, output logic [31:0] q, output logic full);
 // CAM / issue queue that closes its holes
 typedef struct packed {logic v; logic [7:0] t; logic [31:0] d;} e_t; e_t [N-1:0] m, n;
 logic [$clog2(N):0] c;
 always_comb begin n=m; hit=0; q='0; for (int i=N-1;i>=0;i--) if (m[i].v && m[i].t==look) begin hit=1; q=m[i].d; end
  if (pop && hit) begin automatic logic f=0; for (int i=0;i<N;i++) begin if (n[i].v && n[i].t==look) f=1; if (f) n[i] = i==N-1 ? '0 : n[i+1]; end end
  if (push && !full) for (int i=0;i<N;i++) if (!n[i].v) begin n[i] = '{1'b1,tag,d}; break; end end
 always_comb begin full=1; for (int i=0;i<N;i++) full &= m[i].v; end
 always_ff @(posedge clk) if (rst) m<='0; else m<=n;
endmodule
