// sparse decoder: bitmask -> indexes, 8 lanes, prefix counts, compaction
module e03 #(parameter N=16)(input clk, rst, input v, input [N-1:0] m, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [$clog2(N+1)-1:0] n, output logic [N-1:0] vo, output logic [N*4-1:0] ixs);
 logic [N-1:0][7:0] c; logic [N-1:0][3:0] ix; int p; always_comb begin c='0; ix='0; p=0; for (int i=0;i<N;i++) if (m[i]) begin c[p]=d[i]; ix[p]=i[3:0]; p++; end end
 logic [2*N-1:0][7:0] sb; logic [5:0] f; wire [5:0] fn=f+(v?6'(p):6'd0); always_ff @(posedge clk) if (rst) begin f<='0; vo<='0; sb<='0; end else begin logic [2*N-1:0][7:0] t; t=sb; if (v) for (int i=0;i<N;i++) if (f+i<2*N && i<p) t[5'(f+i)]=c[i]; if (fn>=N) begin q<=t[N-1:0]; vo<='1; sb<=t>>(8*N); f<=fn-N; end else begin vo<='0; sb<=t; f<=fn; end end
 assign n=5'(p); assign ixs=ix;
endmodule
