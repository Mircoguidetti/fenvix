// fp16 multiply-add by hand
module a2(input logic clk, input logic [15:0] a,b,c, input logic en, output logic [15:0] q, output logic [4:0] lzo);
 logic sa,sb,sc; logic [4:0] ea,eb,ec; logic [10:0] ma,mb,mc; logic [21:0] mp; logic signed [7:0] ep, d; logic [35:0] x,y0,s; logic ss; logic [5:0] lz; logic signed [8:0] er; logic [35:0] n; logic [10:0] mr; logic g,st; logic [15:0] r;
 always_comb begin {sa,ea}=a[15:10]; {sb,eb}=b[15:10]; {sc,ec}=c[15:10]; ma={|ea,a[9:0]}; mb={|eb,b[9:0]}; mc={|ec,c[9:0]};
  mp=ma*mb; ep=$signed({3'b0,ea})+$signed({3'b0,eb})-15; d=ep-$signed({3'b0,ec});
  x={1'b0,mp,13'b0}; y0={2'b0,mc,23'b0};
  if (d>=0) y0 = d>35 ? 36'(|mc) : (y0>>d) ; else x = -d>35 ? 36'(|mp) : x>>-d;
  if (sa^sb^sc) begin if (x>=y0) begin s=x-y0; ss=sa^sb; end else begin s=y0-x; ss=sc; end end else begin s=x+y0; ss=sc; end
  lz=36; for (int i=0;i<36;i++) if (s[i]) lz=6'(35-i);
  n=s<<lz; er=(d>=0? 9'(ep):$signed({4'b0,ec}))+2-$signed({3'b0,lz}); {mr,g}=n[35:24]; st=|n[23:0];
  if (g && (st||mr[0])) begin {er[0],mr}={er[0],mr}+1; end
  if (s==0) r='0; else if (er>=31) r={ss,5'h1f,10'b0}; else if (er<=0) r={ss,15'b0}; else r={ss,er[4:0],mr[9:0]}; end
 always_ff @(posedge clk) if (en) begin q<=r; lzo<=lz[4:0]; end
endmodule
