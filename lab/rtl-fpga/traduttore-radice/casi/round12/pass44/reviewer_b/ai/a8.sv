module a8 #(parameter N=8)(input clk, input [N-1:0][15:0] a, b, c, output logic [N-1:0][15:0] y);
 // bfloat16 multiply add, by hand
 function automatic logic [15:0] fma(input logic [15:0] a,b,c);
  logic [7:0] ea,eb,ec; logic [15:0] mp; logic [9:0] e; logic [23:0] ma,mb,ms; logic [9:0] sh; logic s; logic [4:0] lz;
  ea=a[14:7]; eb=b[14:7]; ec=c[14:7]; mp={1'b1,a[6:0]}*{1'b1,b[6:0]}; e=ea+eb-10'd127; s=a[15]^b[15];
  ma={1'b0,mp,7'b0}; mb={2'b01,c[6:0],15'b0};
  if ($signed(e) >= $signed({2'b0,ec})) begin sh=e-ec; mb = sh>24 ? '0 : mb>>sh; end else begin sh=ec-e; ma = sh>24 ? '0 : ma>>sh; e=ec; end
  if (s==c[15]) ms=ma+mb; else if (ma>=mb) ms=ma-mb; else begin ms=mb-ma; s=c[15]; end
  lz=24; for (int i=0;i<24;i++) if (ms[i]) lz=23-i;
  ms = ms<<lz; e = e + 1 - lz;
  if (ms==0 || $signed(e)<=0) return 16'h0; if ($signed(e)>=255) return {s,8'hff,7'h0};
  return {s,e[7:0],ms[22:16]};
 endfunction
 always_ff @(posedge clk) for (int i=0;i<N;i++) y[i]<=fma(a[i],b[i],c[i]);
endmodule
