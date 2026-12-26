module fp(input [15:0] a,b, output logic [15:0] y, output logic nan, output logic inx); // half add
 wire sa=a[15], sb=b[15]; wire [4:0] ea=a[14:10], eb=b[14:10]; wire [10:0] ma={|ea,a[9:0]}, mb={|eb,b[9:0]}; wire sw={ea,a[9:0]}<{eb,b[9:0]};
 wire [4:0] el=sw?eb:ea, es=sw?ea:eb; wire [10:0] ml=sw?mb:ma, ms=sw?ma:mb; wire [4:0] ed=(el==0?5'd1:el)-(es==0?5'd1:es); logic [25:0] sh; logic [14:0] r; logic [3:0] lz; logic [15:0] t; logic [5:0] e;
 always_comb begin sh={ms,15'b0}>>ed; r={1'b0,ml,3'b0}+((sa^sb)?-{1'b0,sh[25:13],|sh[12:0]}:{1'b0,sh[25:13],|sh[12:0]}); lz=0; for(int i=0;i<14;i++) if(r[i]) lz=4'(13-i); e={1'b0,el==0?5'd1:el}; inx=0;
  if(r[14]) begin t={1'b0,r[14:1],r[0]}; e=e+1; end else if(e>lz) begin t={1'b0,r[13:0]<<lz,1'b0}; e=e-lz; end else begin t={1'b0,r[13:0]<<(e-1),1'b0}; e=0; end
  if(t[3] && (t[4]|(|t[2:0]))) begin t=t+16'h10; inx=1; end nan=(&ea&&|a[9:0])||(&eb&&|b[9:0])||(&ea&&&eb&&(sa^sb)); y= nan?16'h7e00:(&ea)?a:(&eb)?b:{(sw?sb:sa)&(|r|(sa&sb)),e[4:0]+5'(t[15]),t[13:4]}; end
endmodule
