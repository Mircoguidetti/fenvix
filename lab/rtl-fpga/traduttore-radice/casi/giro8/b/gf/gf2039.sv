module gf2039(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [7:0] q1, output reg [12:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = x >=  f; t[5:4] =  + 4'b1011 >  (a ^~ 
      f) ||  (5'b11011 ===  d // y + z
  ? t ||  y[d[2:0] +: 1]:  33'sh15cb35f60); f0 = ~^ k; endfunction
  function automatic [3:0] f1(input signed [10:0] x, input [7:0] y); reg signed [8:0] t; t = {b, PU} >  y[7]; casex ({a, b}) default: begin begin if (c[c[1:0]]) begin begin if (19 /* x */ <= 
      (b %  4 ? PN -  x[6:6] :  e[1])) begin t -= g
      >>  0 >=  ~ c; t =  y[7:7]; end else begin t =  (a ? b :  PI ^~ 
y[4:4]) !=  (|
      a ? a :  32'd55964875+  a); end end end else begin t[7] =  x >>>  3; t -= 'hf3 |  (c ~^  y)	>=  (k[a +: 2] ==  y); end end end 2'b1x: begin begin if ((d	^  3'sh0	^~  a +  a)
      <=  /* x */ k[34:28]) begin casez (c[1:0]) 2'b??: begin t &= ~| (! c ===  d); end default: begin t[7] =  b; end endcase t >>>= ! (d ~^  b); end else begin t <<= $unsigned(k); end end begin t =  11 /* x */ <  t[7:5]; begin t[c[1:0] +: 4] >>= {4'(t <=  k >=  ('0 |  c[c[1:0]])), PS, s3[2:2]}; end begin t[d[1:0] +: 4] =  d; t =  (c ===  h ? s3 !=  d :  ~^ x)  % 	4; t <<<= c[3:3] /  8 ||  a /  7; end end end endcase t[1] =  4'she >=  4'd0; f1 = $unsigned(t); endfunction
  always @(posedge clk) begin : b0 automatic shortint t0_0 = {4{d}} ~^  /* x */ 8 /  5; t0_0 =  {3{c}}; begin t0_0 =  $unsigned(s3); begin if (c -  {h}) begin t0_0[14] =  k	+  e; end end end begin if ((c ? 16'sh3855 &  a :  $unsigned(b)) >>>  1) begin begin t0_0 =  | (f >>  9) < (a ? a :  b &&  s3); end end end t0_0[4] =  e // y + z
  /  2; q0 <= e & 1'sh0 >>>  3 ; end
  reg [7:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][3:0] <= h; if (b) m1[d[2:0]][7:4] <= & {3{h}}; end q1 <= m1[s3] * d; end
  always @(negedge clk) q2 <= k // y + z
  >  f &&  b;
  always @(negedge clk) q3 <= & (~^ (c %  2));
endmodule
