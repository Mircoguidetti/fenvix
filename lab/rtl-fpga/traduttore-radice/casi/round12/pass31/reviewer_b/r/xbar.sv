module rra #(parameter N=3)(input clk, input rst, input [N-1:0] r, input en, output logic [N-1:0] g); logic [$clog2(N)-1:0] p; always_comb begin g='0; for(int k=1;k<=N;k++) begin int j; j=(p+k)%N; if(r[j]&&g=='0) g[j]=1'b1; end end
 always_ff @(posedge clk) if(rst) p<='0; else if(en) for(int k=0;k<N;k++) if(g[k]) p<=k[$clog2(N)-1:0]; endmodule
module xbar #(parameter N=3,M=4,W=10)(input clk, input rst, input [N-1:0] v, input [N-1:0][1:0] dst, input [N-1:0][W-1:0] d, output logic [N-1:0] rdy, output logic [M-1:0] ov, output logic [M-1:0][W-1:0] od, input [M-1:0] ord);
 logic [M-1:0][N-1:0] rq, gr; always_comb foreach(rq[m,n]) rq[m][n]=v[n]&&dst[n]==m;
 for(genvar m=0;m<M;m++) begin:o rra #(N) a(clk,rst,rq[m],ord[m]&|rq[m],gr[m]); assign ov[m]=|rq[m]; always_comb begin od[m]='0; for(int n=0;n<N;n++) od[m]|= {W{gr[m][n]}}&d[n]; end end
 always_comb begin rdy='0; foreach(rdy[n]) rdy[n]=gr[dst[n]][n]&ord[dst[n]]; end
endmodule
