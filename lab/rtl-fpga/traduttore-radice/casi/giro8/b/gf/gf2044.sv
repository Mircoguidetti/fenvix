module gf2044_c1 #(parameter N = 1, parameter signed [5:0] K = -8) (input clk, input [3:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf2044(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output [23:0] q1, output reg signed [12:0] q2, output [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [3:0] x, input signed [7:0] y); reg [8:0] t; t = ~^ g <  (h &&  h[a +: 4] >>>  2); begin if (+ y[3:2] ~^  k[s3 +: 4]) begin begin if (x <  e >=  (b !=  // y + z
  s3 /  3)) begin t =  f ? $signed(t[7:7] >=  y) :  - b; end else begin t =  d[c[2:0]]	/  16; end end end else begin begin if (k[39:36]) begin t ^= f[12:10]
&&  (PI ? 33'd1599157607 :  11) >>>  4; end else begin t[7:5] =
 k[c +: 2] -  f <  e[d[7:5]] & 	(f <=  s3 &  e >  f); end end end end f0 = b; endfunction
  function automatic signed [7:0] f1(input signed [3:0] x, input [2:0] y); reg signed [4:0] t; t = d ? $unsigned(b) : // y + z
   x <  t |   y ~^  x; t[1:1] =  1'd1 <<<  9; begin if ({f}) begin t[1:1] =   h[d[4:0]]; begin if (k	<<  8 | 
(5'd13 |  c ^ 
      s3)) begin t[2] =  $unsigned(y[0] +  e) &  e; begin t &= x
      -  (x[3:2] >  h[g[4:0]]); end end end end end begin if (|(b &  e ? t[4:1] :  d)) begin begin if ((e ? b ^   k  :  ^ h) &  (t |   0) >>>  8) begin t[1] += e >>  (g &  9 -  c); end end end else begin t =  c == 
! b  >  unsigned'(f); begin casex (c[1:0]) 2'b?x: begin t >>>= PI; end default: begin t =  s3 ~^  (1'd1 ? e /* x */ ~^  d :  ! a); end endcase t =  x[2:2] %  4'sd5; t =
       s3[1:1]; end end end if ({x}) return {8'(s3), b}	===  c; return t; endfunction
  logic [7:0] w0; always @(*) begin w0 = c; begin if ((g[5] /* x */ ? e |  d :  unsigned'(b)) // y + z
  |  (32'd3224011929 >=  b) <<  w0) begin begin w0 =  {k[21:20]}; end end else begin begin if (- g) begin w0[c[1:0] +: 2] &= ~ (~^ b); w0[7] = ~& k[35:24]; end else begin begin if (t5'((a ? k[9] :  k[32:3]) <<<  3)) begin w0 =  $unsigned(2'sh1 %  8); w0[7:7] =  g >>>  4 ^~  3; end else begin w0[3] =  + {PS}; w0 <<<= t5'(k ? s3~^  f[s3 +: 3] :  -g); end end w0 =  h -  (b	>>  f[d[2:0] +: 3]) <<  1; end end end end w0 |= ! ((w0 ~^  e) ===  s3 -  1); end
  always @(posedge clk) q0 <= w0;
  wire [15:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf2044_c1 u1 (.clk(clk), .x(g !=  ~^ b), .y({5'(d[c[2:0]]	^~  k), 12'(h
? g :  b)} ? a /* x */ : /* x */  s3[0]), .v(v1), .z(z1));
  always @(posedge clk) begin : b2 automatic byte t2_0 = e[d[7:5]]; case ({a, b}) 3'd7, 0: begin case (c[1:0]) 7: begin begin t2_0 =  (33'd8479863248 /* x */ |  w0 ? t2_0 ? b :  e
: t2_0 %  4'sd5) %  // y + z
  3'sd2; end begin t2_0[5] += ! k[a +: 2]; t2_0 =  h ? f :	 3; t2_0 =   a  ^~  c[3:0] &&  f1(e &&  e, b); end end default ; endcase t2_0 =  8'sh95 >  &(f ^~  d[s3]); end 5: begin t2_0[c[1:0] +: 3] =  '0 &  // y + z
  k[d[2:0] +: 2] &&  b !=  k ? k %  3'sd2 :  & t2_0; t2_0[7] += s3 <<  4 >=  h ? 9'(f <=  b) :  t2_0 ? b ^~  a :  f; end default: begin begin t2_0 =  f0(b <= 
      b, t2_0[s3]) |  ! /* x */ e; t2_0[6] = // y + z
   (d >>  1) +  // y + z
  h[20]; t2_0 =	 {1{c[3]}} !=  /* x */ t2_0[c +: 4] >=  b	<=  {k}; end end endcase case (d[7:5]) 0: begin t2_0 =  ~| (g[a +: 4]
>  a) || 
(a !=  1'sh0
||  /* x */ ^ g); casex ({a, b}) 2'b0?: begin t2_0 =  (t2_0 ? c :  c) &  /* x */ 'h6e97bd0f; end 3'd2, 1: begin t2_0 =  {k, k}; end default ; endcase end -2: begin begin if ((c[3] ? d:  a) ||  w0) begin begin if (signed'(b)) begin t2_0 =  t2_0; t2_0 =  {k[18:18]}; end else begin t2_0[7:5] ^= ~ f; end end end end begin if (a) begin t2_0 =  ({c, 4'(c), w0} ? f :  c) !=  h[4]; t2_0[1:0] *= - h; end else begin t2_0 =  b -   (k ? c
:  'h8b) ? k // y + z
  || k
===  b /* x */ :  w0[7:6] <<<  7 >  e[1]; end end end 3'd2: begin t2_0 <<<= 9'b10001101 >>  (c >=  b) -  c; end endcase begin if (f0(| PI, ~ b) +  + (a ^  g)) begin t2_0 =  a; begin if (t2_0 <= 	w0[d[2:0] +: 2]) begin begin if (t2_0 <<  2) begin t2_0[7:5] += (h[30] >  b) <<  9; end end t2_0 = b; end else begin t2_0[1] =  h >>>  9; t2_0[4:3] =   - g[0:0]; end end end else begin t2_0 >>= w0 <<<  6; end end q2 <= f[10:8] ; end
  wire [7:0] w3 = {10'(k[35:32] / 
      16), PS};
  assign q3 = ~^ e >=  (a &  f);
endmodule
