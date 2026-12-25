// top=t
module t(input clk, rst, input [15:0] x, output logic [15:0] y, output logic [7:0] sev, output logic [6:0] seg, output logic [11:0] bcd, output logic [3:0] hist [4], input clr); // misc
 always_comb begin logic [19:0] s; s={12'b0,x[7:0]}; for (int i=0;i<8;i++) begin for (int k=0;k<3;k++) if (s[8+4*k+:4]>=5) s[8+4*k+:4]+=3; s<<=1; end bcd=s[19:8]; end
 function [6:0] sg(input [3:0] d); case(d) 0:sg=7'h3f;1:sg=7'h06;2:sg=7'h5b;3:sg=7'h4f;4:sg=7'h66;5:sg=7'h6d;6:sg=7'h7d;7:sg=7'h07;8:sg=7'h7f;9:sg=7'h6f; endcase endfunction assign seg=sg(bcd[3:0]);
 always @(posedge clk) begin: f integer i; if (rst|clr) for (i=0;i<4;i=i+1) hist[i]<=0; else hist[x[1:0]]<=hist[x[1:0]]+(hist[x[1:0]]!=15); end
 reg [15:0] d1,d2; always @(posedge clk) if (rst) begin d1<=0; d2<=0; y<=0; end else begin d1<=x; d2<=d1; y<=(x+d1*2+d2+2)>>2; end assign sev={8{~|x}}&d2[7:0]; endmodule
