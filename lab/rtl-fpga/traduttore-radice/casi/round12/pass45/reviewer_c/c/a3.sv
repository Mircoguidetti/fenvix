// top a3_fma
// top a3_cvt
// top a3_blk
// bf16 fma with guard bits, rounding to nearest even; block floating point
module a3_fma(input logic clk, input logic [15:0] a,b,c, output logic [15:0] y);
 typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
 bf_t x,z,w,r; assign x=a, z=b, w=c;
 logic sp,sub; logic signed [9:0] ep,ec,d; logic [15:0] mp; logic [26:0] big,sml; logic [27:0] sum; logic st; logic [4:0] lz; logic [27:0] nrm; logic signed [10:0] er; logic up;
 always_comb begin
  sp=x.s^z.s; mp={|x.e,x.m}*{|z.e,z.m}; ep=10'(x.e)+10'(z.e)-10'sd127; ec=10'(w.e); d=ep-ec; sub=sp^w.s;
  if (d>=0) begin big={1'b0,mp,10'b0}; {sml,st}={1'b0,{|w.e,w.m},19'b0} >> (d>27?27:d); er=ep; end
  else begin big={2'b0,|w.e,w.m,17'b0}; {sml,st}={1'b0,mp,11'b0} >> (-d>27?27:-d); er=ec; end
  sum = sub ? {1'b0,big}-{1'b0,sml}-28'(st) : {1'b0,big}+{1'b0,sml};
  r.s = d>=0?sp:w.s; if (sum[27]) begin sum=-sum; r.s=~r.s; end
  lz=5'd28; for (int i=0;i<28;i++) if (sum[i]) lz=5'(27-i);
  nrm = sum << lz; er = er - 11'(lz) + 11'sd3; up = nrm[19] && (|nrm[18:0] || st || nrm[20]);
  {r.e,r.m} = {er[7:0],nrm[26:20]} + 15'(up);
  if (sum==0 || er<=0) r='0; else if (er>=255) r='{s:r.s,e:'1,m:'0};
  if (&x.e || &z.e || &w.e) r=16'h7fc0;
 end
 always_ff @(posedge clk) y<=r;
endmodule
module a3_cvt(input logic clk, input logic signed [31:0] i, input logic [15:0] f, output logic [15:0] fo, output logic signed [15:0] io);
 logic [31:0] m; logic [5:0] lz; logic [15:0] r; logic signed [39:0] t;
 function automatic logic [5:0] clz(input logic [31:0] v); clz=0; for (int k=31;k>=0;k--) begin if (v[k]) return clz; clz++; end endfunction
 always_comb begin m = i<0 ? -i : i; lz=clz(m); m <<= lz; r={i[31],8'(8'd158-lz),m[30:24]}; if (lz[5]) r='0; else r[14:0] += 15'(m[23] & (m[24]|(|m[22:0]))); end
 always_comb begin t = 40'({1'b1,f[6:0]}); if (f[14:7] < 127) t=0; else if (f[14:7] > 142) t=40'h7fff; else t = f[14:7]>=134 ? t<<(f[14:7]-134) : t>>(134-f[14:7]); if (f[15]) t=-t; end
 always_ff @(posedge clk) begin fo<=r; io<=16'(t); end
endmodule
module a3_blk #(parameter N=4)(input logic clk, input logic signed [N-1:0][15:0] x, output logic signed [N-1:0][7:0] m, output logic [3:0] e);
 logic [15:0] o; logic [3:0] s;
 always_comb begin o='0; for (int i=0;i<N;i++) o |= x[i][15] ? ~x[i] : x[i]; s=0; for (int b=0;b<15;b++) if (o[b] && b>=7) s=4'(b-6); end
 always_ff @(posedge clk) begin e<=s; for (int i=0;i<N;i++) begin automatic logic signed [16:0] t = 17'($signed(x[i])) + (s==0 ? 0 : (17'sd1 << (s-1))); t >>>= s; m[i] <= t > 127 ? 8'sd127 : 8'(t); end end
endmodule
