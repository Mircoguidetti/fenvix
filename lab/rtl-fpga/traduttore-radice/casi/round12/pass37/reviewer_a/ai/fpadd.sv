module fpadd(input logic clk, input logic [15:0] a,b, output logic [15:0] q);
 logic sa,sb,s; logic [4:0] ea,eb,e; logic [10:0] ma,mb; logic [4:0] d; logic [13:0] x,y; logic [14:0] m; logic [3:0] lz; logic sticky; logic [15:0] n;
 always_comb begin
  if (a[14:0] >= b[14:0]) begin {sa,ea}=a[15:10]; ma={|a[14:10],a[9:0]}; {sb,eb}=b[15:10]; mb={|b[14:10],b[9:0]}; end
  else begin {sa,ea}=b[15:10]; ma={|b[14:10],b[9:0]}; {sb,eb}=a[15:10]; mb={|a[14:10],a[9:0]}; end
  d = ea-eb; x={ma,3'b0}; y={mb,3'b0}; sticky=0;
  for (int i=0;i<14;i++) if (i<d) sticky |= y[i];
  y = (d>13)?'0:(y>>d); y[0]|=sticky;
  s=sa; m = (sa==sb)? x+y : x-y; e=ea; lz=0;
  for (int i=0;i<=13;i++) if (m[i]) lz=4'(13-i);
  if (m[14]) begin m = m>>1 | 15'(m[0]); e=e+1; end else if (lz<e) begin m=m<<lz; e=e-5'(lz); end else begin m = m << (e==0?0:e-1); e=0; end
  if (m[2:0]>4 || (m[2:0]==4 && m[3])) m = m+8;
  if (m[14]) begin m=m>>1; e=e+1; end
  n = (m==0)?16'h0:(e==31)?{s,5'h1f,10'h0}:{s,e,m[12:3]};
 end
 always_ff @(posedge clk) q<=n;
endmodule
