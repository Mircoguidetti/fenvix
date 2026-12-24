module gf35(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [3:0] q1, output reg [7:0] q2, output reg [0:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = (5'sh16 <<<  6) +  f; begin if (! f) begin t =  k ^~  y inside {0, [0:47]}; begin casex (e[1:0] + 1) 4: begin t[4:4] <<<= ~^ (g inside {4, [1:52]}); end 2: begin t[4:0] =  - (~| (h ||  b)) &  + /* x */ (b -  (e >=  y)); t[2] =  ~| t5'(f[12:11] inside {3, [3:63]}); end default: begin t[2:1] >>= (32'd1483305904 &&  20'(s3)) <  x[3:1]; t ^= c >=  a ^~ 	(y[2:1]^  s3); end endcase t |= t inside {1, [3:25]}; end end end if (f) return s3; return t; endfunction
  byte r0;
  always @(posedge clk) begin begin if (s3 <<<  5) begin begin if (~| b ? ^ PS :  $unsigned(f[5])) begin begin if (7) begin r0 <=  a inside {6, [3:24]}; r0 <=  & a; end else begin r0[6:2] <=  f0(c, b <<<  7) >=  b +  (a >>>  5) <=  d[6:1] %  5 /  16; r0[d[1:0] +: 4] <=  a ? ((b ? b :  g) ? d <   b : /* x */  k ~^  e[6:6]) >  (b ~^  e ? s3 :
 g)
:  d[6] >=  {a, 6'(c)}; end end end else begin r0 <=  c <  k[33:31] >>>  {11'(s3 >=  e[c +: 1]), g, e[7:5]}; end end end else begin r0[d[1:0] +: 3] <=  ~ (k[5] ? e[c[2:0]]:  k); r0[6:2] <=  $signed(c[c[1:0]] ? s3 : 'h2e80940  && b) +  (f ? |
      f <<<  8 :  ~& d); end end q0 <= r0 ^ d; end
  byte unsigned r1 = 1;
  always @(posedge clk) begin r1[2] <= c <<<  9 <  ({11'(r0), 8'(h ===  'h6), PU} <  g <<<  r0 <<  7); q1 <= r1 + 1; end
  reg signed [6:0] w2; always @(*) begin w2 = (r1
? 5 : |	d) &  !12; w2 -= a; w2 =  e[7:4]; end
  always @(posedge clk) q2 <= w2;
  int w3; always_comb begin w3 = (k >  k) -   f0(18, h); w3 =  s3; end
  always @(posedge clk) q3 <= w3;
  reg signed [6:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= PU; else casex ({a, b}) 2'bx1: begin r4 <=  r1 <<<  // y + z
  8	^~  d[6] >>  5'd7; r4 <=  h[s3 +: 3]; end 2'bxx: begin r4 <=  & (1 >= 
- (k | 
b)); case (s3) 3: begin r4[5:4] <=  f0(k ^  w2 ~^  r1 ===  d, s3)^~  (f ? e[a +: 1] :  19) +  (r0 <<<  9); r4[4:2] <=	 16'd24105 >  (a // y + z
  >=  r1); end 1: begin begin if (& (16'd16696 /  1)) begin r4[2:2] <=  h[16:15] inside {9, [2:14]} &  w2; r4 <= // y + z
   $signed(g &  (b !=  b) >>  (w2[5:3] |  // y + z
  e[6:5])); end else begin r4 <= /* x */  f inside {4, [1:45]}; r4 <=  r1[6:2] >  b ===  d; end end end 4'd8, 0: begin casex (s3) 3'd6: begin r4 <=  b; r4 <=  $unsigned(t5'(d[d[2:0] +: 1] +  r0[5] -  w3)); end 3'bxx?: begin r4[6:5] <=  r1; end 4'd5, 1: begin r4 <=  $unsigned(r1); end default ; endcase end default: begin casex (c) 5'd0, 3: begin r4 <=  f0(e, w2 %  2 >=  w3 ^  r0 /  8); r4[5:4] <=  $signed((c -  15)  %  7); end default: begin r4[5:5] <=  + (f inside {2, [2:13]} &&  (h||  a)); r4 <=  (r1 ? {PU, e[3], 12'(~| b)} : /* x */  e) <= 
g; end endcase end endcase end 2'bxx: begin begin begin if (r1 // y + z
  ||  (r0[c +: 4] ? b :  s3) >>  ! (r1 ^~  6)) begin r4[5:4] <=  w2[0:0] inside {7, [4:75]} ^  {3{w3}}
      -  (a <<  9) ? h !=  r0[2:2] :  ((r1 |  'h36) <=  g +  h) +  k; end end begin r4 <=
 $unsigned({2{r0[c[2:0]]}} ^~  /* x */ 19); r4 <=   4'(g); r4 <=  ((r0[c +: 4] ? s3 :  s3[2:2]) ? w3[4] ~^  a :  c) ^~  w3 <<< 	3; end r4 <=  ~| $unsigned(w3); end r4[0:0] <=  (a -  (b
      ? b : // y + z
   h)) *  ! r0 ? 16'sh8bcb &&  '1 : // y + z
   h[s3 +: 4] &  (w2 // y + z
  ^~  g); end 2'b0x: begin begin if (f0(w3 ? h +  // y + z
  b /* x */ :  f |   b, w2 -  f ? k :	 {3'(18), PU}) <<<  4) begin r4 <=  ~& (r0[7:7] ^~  k[17:10] <<<  r0) |  h ^~  PI; end else begin begin if ({PS, PS, e} *  a) begin r4[6] <=  (h !=  w3) <=  $unsigned(g); r4[4:4] <= e[c[2:0]] +  ~ (b | 
w3 ^~  r1); end end end end end default: begin begin r4[5] <=  (k
      |  e +  a % 
      2)
      *  (^ (r0 &&  f) >=  w2); end begin r4 <=  r0 %  2 != 
      ~ r0; begin r4 <=  b * (b // y + z
  >>  4'd8 && 	e); r4[4] <=  w2; r4 <=  f0({1{a}}, d); end begin if (r1[a +: 3] <<< 7 ^~  w3) begin r4 <=  {7'({r0, s3})}; end end end end endcase
  always @(posedge clk) q4 <= r4;
endmodule
