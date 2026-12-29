// fp16 multiply + fma-like with denormals and rounding modes
module b09(input clk, input [15:0] a,b, input [1:0] rm, input v, output logic [15:0] y, output logic [4:0] fl);
 typedef enum logic [2:0] {ZERO,SUBN,NORM,INF,QNAN,SNAN} cls_e;
 function automatic cls_e cls(input [15:0] x); if (x[14:10]==31) return x[9:0]==0?INF:x[9]?QNAN:SNAN; else if (x[14:10]==0) return x[9:0]==0?ZERO:SUBN; else return NORM; endfunction
 function automatic [3:0] clz(input [10:0] m); casez (m) 11'b1??????????:clz=0; 11'b01?????????:clz=1; 11'b001????????:clz=2; 11'b0001???????:clz=3; 11'b00001??????:clz=4; 11'b000001?????:clz=5; 11'b0000001????:clz=6; 11'b00000001???:clz=7;11'b000000001??:clz=8;11'b0000000001?:clz=9;11'b00000000001:clz=10; default:clz=11; endcase endfunction
 cls_e ca,cb; logic s; logic [10:0] ma,mb; logic signed [7:0] ea,eb,e; logic [21:0] p; logic [21:0] pn; logic [23:0] ps; logic st; logic [10:0] m; logic g,up; logic [11:0] mr; logic signed [7:0] sh; logic [15:0] r; logic [4:0] f;
 always_comb begin ca=cls(a); cb=cls(b); s=a[15]^b[15]; ma={ca!=SUBN&&ca!=ZERO,a[9:0]}; mb={cb!=SUBN&&cb!=ZERO,b[9:0]};
  ea = (ca==SUBN?8'sd1:$signed({3'b0,a[14:10]})) - $signed({4'b0,clz(ma)}); eb=(cb==SUBN?8'sd1:$signed({3'b0,b[14:10]})) - $signed({4'b0,clz(mb)});
  ma <<= clz(ma); mb = mb << clz(mb); p = ma*mb; e = ea+eb-8'sd15; if (p[21]) begin pn=p; e=e+8'sd1; end else pn=p<<1; f='0;
  sh = e < 1 ? 8'sd1 - e : 8'sd0; if (sh>23) sh=23; {ps} = {pn,2'b0} >> sh; st = |({pn,2'b0} & ~(24'hffffff << sh)); if (e<1) e=0;
  m=ps[23:13]; g=ps[12]; st |= |ps[11:0]; case(rm) 0: up=g&(st|m[0]); 1: up=0; 2: up=s&(g|st); 3: up=~s&(g|st); endcase
  mr={1'b0,m}+up; if (mr[11]) begin mr>>=1; e++; end else if (e==0 && mr[10]) e=1;
  r = {s,e[4:0],mr[9:0]}; f[0]=g|st; f[1]=f[0]&&e==0; if (e>=31) begin r={s,5'h1f,10'b0}; f[2]=1; f[0]=1; end
  if (ca==ZERO||cb==ZERO) begin r={s,15'b0}; f=0; end if (ca==INF||cb==INF) begin r={s,5'h1f,10'b0}; f=0; if (ca==ZERO||cb==ZERO) begin r=16'h7e00; f[4]=1; end end
  if (ca inside {QNAN,SNAN} || cb inside {QNAN,SNAN}) begin r=16'h7e00; f=0; f[4]=ca==SNAN||cb==SNAN; end end
 always_ff @(posedge clk) if (v) begin y<=r; fl<=f; end
endmodule
