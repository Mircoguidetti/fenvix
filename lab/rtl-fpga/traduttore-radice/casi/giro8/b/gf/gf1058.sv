module gf1058(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [3:0] q1, output reg [12:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [2:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else begin if ($signed(9'(a <=  a))) begin begin if (b &&  5'd10) begin r0[1:1] <=  {11'(- 'h9a), PS, PS} <  | f <<  // y + z
  (b <<  2); r0 <=  a &&  (a &&  d)	^  h[a +: 1]; end end begin if (s3[1] ? ~ (e ~^  f) :  {f[a +: 1], PU, d} *  g) begin r0 <=  e !=  (c ^~  f[d[2:0] +: 1] <=  d[0]); r0 <=
 b >>  3; end else begin r0 <=  ~^ b %  5; r0 <= // y + z
   f; end end end else begin casez (d[7:5]) -1: begin casex (c) 4'd2: begin r0 <=  & (k[c +: 2] *  e[2] &&  $signed(d)); r0[1] <=  k[d[2:0] +: 4] ? (k &&  f[9:9]) <<  2 :  {PU}; end default ; endcase end 3'b?10: begin begin r0 <= {d, h[c +: 2], e} >=  a; r0 <=  signed'(e[c +: 3]); end r0[2:2] <=  f; end default: begin begin r0 <=  (h ~^  s3) >>>  (f &&   b); r0[1] <=  {g[s3 +: 1], d, 9'(b <<<  2)}; end begin r0 <=  h; r0 <=  $signed($unsigned(k)); r0 <=  | (~ (f<=  c)); end end endcase begin if ({d, a}) begin r0 <=  ~^ (k ==  b ^  c); end end end end
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [11:0] t1_0 = & (f ? 5'd2 ? f /* x */ :  b:  19 ^~  h); automatic logic [30:0] t1_1 = c; begin if ((t1_1? d[5] :  $unsigned(h)) >  (t1_0[11:11] /* x */ !=  (e !=  c))) begin case (s3) 5: begin begin if (4'({d[d[7:5]], r0})) begin t1_1[14] >>= -
(c <<  5); end else begin t1_0 =  10 -   k ? h :  (32'd2528617621 >=  3'd2) >>>  4; end end end 0: begin begin if (33'sh171557683) begin t1_1 =  {c, g, PS}; t1_1[8:7] =  a *  f<=  & (d[3:2] ? c :  16'sh1869); end end end default: begin t1_1 ^= ~& s3; end endcase t1_1[20] >>>= f >>  (e ^  16'd44146); end end t1_1[28:21] =  ~|
      c[3]
      ~^  16'sh4d6 /  5'd9 ? t1_1 ^~   f !=  3'sh5 :
       h ~^  c %  2; q1 <= '1 * 
a ; end
  always @(posedge clk) begin : b2 automatic logic [31:0] t2_0 = a ~^  19; automatic byte t2_1 = 20'(b >>>  7 ^  k[36:35] /* x */ >>>  1); t2_1 =  h |  // y + z
  (t2_1[7:7] ||  c) *  ~| d; case (s3) 3: begin case (d[7:5]) 3'd3: begin t2_1 =  $signed(t2_0 %   5'd9); end 4'd15, 1: begin t2_1 =  ~^ h %  5'd9; end 4'd2, 0: begin begin if (t2_0 <<<  0) begin t2_1[5] <<<= unsigned'(1'd0 %  16 >>>  4); end else begin t2_0[24] &= a >=  (a <=  b) ? g :  b +  c // y + z
  ? f :  t2_0[s3 +: 2]; t2_0 =  16'd35602 -  (f ~^ 
s3[2:2])? a :  9'(s3[2:2]); end end end 3'd5: begin case (d[7:5]) 4'd11, 3: begin t2_0 >>>= ^ d; t2_1 =  3'b10; end -3: begin t2_1[7:7] >>= s3  <= 
      $signed(b); t2_0[22] -= {g, g[d[2:0] +: 3], PS}; end 3'd0: begin t2_1 >>>= (f >  16'b100100011101000) <<<  5 &&  4 < 
      s3; end 3'd6: begin t2_1 =  (a <=  s3) <<  0; end endcase end default: begin t2_1[c[1:0] +: 4] =  a /  5; begin if (g) begin t2_0[31:14] >>= (h[g[4:0]] <=  (b ||  d[c[2:0]])) +  (~& t2_1 ~^  g /  5); end else begin t2_0 *= f; t2_0 += r0[1] ? unsigned'(9'sh2a ===  b) // y + z
  :  {s3[2]}; end end end endcase end 4'd2, 2: begin t2_0 <<= d; t2_1 =  9'(e %  3'sd2) >  (f[s3 +: 4] >=  (s3 ? g[8:7]
:  a)); end 2: begin case (e[1:0] + 1) default ; 0: begin begin if (a |   4'b1100) begin t2_0 |= 8'b111110
      <<<  a; t2_1[c[1:0] +: 2] =  e >>>  7; end end begin if (d) begin t2_0 =  b !=  $unsigned(r0 +  a); t2_0 =  (r0[0:0] ||  5'b11001) %  2 >>  ~& 9'b11001101; end else begin t2_1 =  a ||  ~^ t2_0 /  4; t2_0[13] =  h; end end end endcase end default: begin t2_0[19:6] -= b <<<  4 >>>  $signed(r0) *  (e^~  e); begin if (t2_0 ===  ~ h[g[4:0]] >=  33'sh4b0c8412) begin begin if (~^ // y + z
  PN >=   {a, h[g[4:0]]}) begin t2_0[18] =  e // y + z
  >=  f[5:0] %  16; t2_0[16] =  9'(c -  /* x */ byte'(k)); end else begin t2_0[c[1:0] +: 1] =  k
      +  s3; end end end end end endcase t2_1 =  (b <=  t2_0) <<<  1; t2_1 =  a <<  3; q2 <= (c ? a // y + z
  :  $unsigned(h)) <=  (t2_1[7:3] ? s3 :  6) ; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = f[10:8]; automatic int t3_1 = g ? f[12:4] >>>  3 :	 r0; begin if (h) begin begin if (3'b11) begin t3_1[d[1:0] +: 3] =   ~& (- (e ||  16'd60514)); t3_0 = /* x */  b^~  a; end else begin begin if (~ a *  $signed(a)) begin t3_0[4] =
 r0  - 
      'ha4 >>>  c ? g
      : // y + z
   g[13:11]^  'h14fa2664; t3_0 =  unsigned'(b ||  b -  f); end else begin t3_1[5] =  14 >  20 %  7 != 
      f; t3_1[c[1:0] +: 3] -= byte'(a); end end casex (c) 4'b1?x0: begin t3_0 =  {5'(1'd0
      >  c), s3, r0[2:2]}; end 4'b1?01: begin t3_1 <<= s3; t3_1 -= h -  /* x */ (e &&  a); end 4'bx?10: begin t3_1 &= c[2:0] /* x */ -  b >  'h7a // y + z
  <  &0; t3_1[c[1:0] +: 3] =  t3_1[30:30]; end 4'bx?0?: begin t3_0 *= (e >  (f[11:5] ==  r0)) -  (f ~^  t3_0); t3_1[c[1:0] +: 3] =  t3_1 %  5'd9; end default: begin t3_1 = /* x */  h; t3_0 =  ((b	|  f) ===  d %  /* x */ 4)>   ($unsigned('0) <  {1{s3}}); end endcase end end end end begin if (t3_1 ? d :  g) begin t3_0 =  {4{t3_1}}; t3_1 =  (t3_0|  a) <=  s3 ^~  - (d ? a :  b); end else begin begin if (& (d /* x */ +  k ~^  32'd4200123481)) begin t3_0[2:1] =  + (g *  /* x */ PI); t3_0[6] =  + r0; end else begin t3_1 =  b // y + z
  & 
c; end end end end q3 <= ~
      (a // y + z
  ^~  h) ; end
endmodule
