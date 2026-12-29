// 2: float add by hand
module fadd(input logic clk, input logic [15:0] a,b, output logic [15:0] y);
 logic [4:0] ea,eb,e; logic [10:0] ma,mb; logic sa,sb,s; logic [13:0] x,z; logic [14:0] m; logic [3:0] lz; logic [4:0] d;
 always_comb begin
  if (a[14:0]>=b[14:0]) begin {sa,ea}=a[15:10]; ma={|a[14:10],a[9:0]}; {sb,eb}=b[15:10]; mb={|b[14:10],b[9:0]}; end
  else begin {sa,ea}=b[15:10]; ma={|b[14:10],b[9:0]}; {sb,eb}=a[15:10]; mb={|a[14:10],a[9:0]}; end
  d=ea-eb; x={ma,3'b0}; z={mb,3'b0}>>d; z[0]=z[0] | |({mb,3'b0} & ((14'd1<<d)-14'd1));
  m = sa==sb ? x+z : x-z; s=sa; lz=0; for(int i=0;i<=14;i++) if(m[i]) lz=4'(14-i);
  if(m=='0) begin e=0; m=0; end else if (m[14]) begin m = {1'b0,m[14:2],m[1]|m[0]}; e=ea+1; end else if (ea > lz-1) begin m = m << (lz-1); e = ea-(lz-1); end else begin m = m << (ea==0?0:ea-1); e=0; end
 end
 always_ff @(posedge clk) y <= {s, e, 10'(m[12:3] + (m[2]&(m[3]|m[1]|m[0])))};
endmodule
module fpt(input logic clk, input logic [15:0][15:0] a, output logic [15:0] y); logic [15:0] t[1:31]; for(genvar i=0;i<16;i++) assign t[16+i]=a[i]; for(genvar i=1;i<16;i++) fadd u(clk,t[2*i],t[2*i+1],t[i]); assign y=t[1]; endmodule
module tr(input logic clk, input logic en, dir, input logic [15:0][7:0] d, output logic [15:0][7:0] q); logic [7:0] m[16][16]; always_ff @(posedge clk) if(en) for(int i=0;i<16;i++) for(int j=0;j<16;j++) m[i][j] <= dir ? (j==0 ? d[i] : m[i][j-1]) : (i==0 ? d[j] : m[i-1][j]); always_comb for(int k=0;k<16;k++) q[k]=dir?m[k][15]:m[15][k]; endmodule
module arb #(N=16)(input logic clk, rst, input logic [N-1:0] r, output logic [N-1:0] g); logic [$clog2(N)-1:0] p; logic [2*N-1:0] dd; always_comb begin dd={r,r}; g='0; for(int i=0;i<N;i++) begin automatic int k=(i+p)%N; if(r[k] && g=='0) g[k]=1; end end always_ff @(posedge clk) if(rst) p<=0; else for(int i=0;i<N;i++) if(g[i]) p<=$clog2(N)'(i+1); endmodule
module xb(input logic clk, rst, input logic [15:0] v, input logic [15:0][3:0] dst, input logic [15:0][31:0] d, output logic [15:0][31:0] q, output logic [15:0] qv, rdy); logic [15:0][15:0] rq,gn; for(genvar o=0;o<16;o++) begin for(genvar i=0;i<16;i++) assign rq[o][i]=v[i]&&dst[i]==o; arb #(16) a(clk,rst,rq[o],gn[o]); always_ff @(posedge clk) begin qv[o]<=|gn[o]; for(int i=0;i<16;i++) if(gn[o][i]) q[o]<=d[i]; end end always_comb begin rdy='0; for(int o=0;o<16;o++) rdy|=gn[o]; end endmodule
