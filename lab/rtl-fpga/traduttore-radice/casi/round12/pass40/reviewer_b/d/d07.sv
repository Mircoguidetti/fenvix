module d07(input clk, input [31:0] f, input signed [31:0] n, input [1:0] op, output logic signed [31:0] i, output logic [31:0] g, output logic [7:0] q8, output logic nx);
 logic signed [9:0] e; logic [23:0] m; logic [55:0] sh; logic [31:0] mag; logic [31:0] an; logic [4:0] lz; logic [31:0] nn; logic [24:0] r; logic [7:0] ex;
 always_comb begin e=$signed({2'b0,f[30:23]})-10'sd127; m={|f[30:23],f[22:0]}; sh={32'b0,m}; if (e>=0 && e<32) sh=sh<<(e+9); else if (e<0) sh = e < -32 ? '0 : (sh<<9)>>(-e); mag=sh[55:32]; mag = 32'(sh>>32); 
  unique if (f[30:23]==8'hff && f[22:0]!=0) i=32'sh7fffffff; else if (e>=31) i=f[31]?32'sh80000000:32'sh7fffffff; else i=f[31]?-$signed(mag):$signed(mag); end
 always_comb begin an = n<0 ? $unsigned(-n) : $unsigned(n); lz=0; for (int k=31;k>=0;k--) if (an[k]) begin lz=5'(31-k); break; end nn=an<<lz; r={1'b0,nn[31:8]}+(nn[7]&(|nn[6:0]|nn[8])); ex=8'd158-lz+r[24]; g = an==0?'0:{n<0,ex,r[24]?r[23:1]:r[22:0]}; nx=|nn[7:0]; end
 always_ff @(posedge clk) case (op) 0: q8<= (i>127)?8'd127:(i<-128)?8'h80:i[7:0]; 1: q8<=8'((n*32'sd77+32'sd32768)>>>16); 2: q8<=n[31:24]/((n[3:0]==0)?4'd1:n[3:0]); 3: q8<=8'(n%32'sd100); endcase
endmodule
