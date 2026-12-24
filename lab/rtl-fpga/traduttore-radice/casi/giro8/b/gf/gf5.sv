module gf5_c1 #(parameter N = 3, parameter signed [5:0] K = -13) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf5(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output [27:0] q1, output reg [0:0] q2, output reg signed [7:0] q3, output reg signed [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input [2:0] y); reg [4:0] t; t = k[d[2:0] +: 3] >  (g <  b -  x[6:1]) %  g; case (c[1:0]) -3: begin t ^= y ? - g[14:13] :  3'd0; t[4:4] =  f ~^  ~ (~ f[s3 +: 3]); end 1: begin begin if (~| (16'sh280b ==  t)) begin begin if (c
      *  x[3:0]) begin t =  c <  /* x */ y[2]; t =  $signed(k <<  k <=  9); end else begin t |= t <<  ^ c[c[1:0]]; end end t[4:4] *= 16'b110011000000111 <<   7; end else begin begin if (x  >  d) begin t <<= x; t += ('0 ===  'hfb) +  {PS, t}; end end t[4:4] += | s3 -  (PS /* x */ !=  c ? a ~^  int'(y) :  b !=  d); end end t ^= ~^ 12 >>>  4; end 3'd1, 1: begin casex (s3) 3'b0x1: begin t &= (x[5] +  e |  {1'(x), PS, 6'(t >>  7)}) >  (d &&  + y); case (s3) -3: begin t =  & (~ d[d[2:0] +: 1] ~^  g[c +: 2]); t =
 | b; end 4: begin t =  c +  (d +  (d <<  /* x */ 0) ? y :  c /  4); end 4: begin t =  int'(5'd12 *  (k ^  g +  y)); t[1] >>= ~ (s3 ? 9 // y + z
  :  k /  5); end default: begin t[4] =  {d}; t[4:4] = /* x */  (t >>  7 &  a	? (h[28:14] inside {6, [1:67]}) // y + z
  /  1 :  s3) %  3; end endcase end 3'b10x: begin begin t =  a  |   $unsigned(h) >>  1; t &= + (({4'(f), e}  <<  3)  - 
k); end end 3'b10?: begin begin if (((s3 ^~  x /  16) >=  signed'(^ g)) -  (f === (h ||  b))) begin t >>= ('h4739f45f ^~  y[2:2] <=  (16'd7536
      ? t :  g)) <<  3; end end end default ; endcase begin begin if (a) begin t =  {t}; end end t[2:2] =
       x[4]
      ==  c ==  d[c +: 1] &  y |  e *  h >  e>>>  h ^  e *  x[2:0] >>>  4; begin if (~ ((y[1:0] ? h :  g[6:1]) ||  b inside {6, [1:60]}) <=  (k ==  (& x !=  b))) begin t >>= ~^
(y ? 20 :  s3) <  (e[7:4] >>>  d[6:5] >= y &  (x[7:7] |  ! h[g[4:0]])); t += {1{PU}}; end else begin t =  2; t[4:1] =	 $signed($unsigned(-k)); end end end end default: begin begin if (- (s3[2:1] +  ~& s3) >  e) begin t[4:3] =  d[s3]; begin t =  byte'((9'sh83<=  t) /* x */ >>  9) %  // y + z
  3; t <<= ~ (2 < 	(f[d[2:0] +: 3]
&&  b) ? h[d[4:0]] ? y :  b :  g >> 
6); t =  (d ? d // y + z
  :  & g) <  (a >  (a inside {0, [1:69]})); end end end t &= s3 inside {3, [1:72]} ^~  t %  7; end endcase f0 = ~^ (1 /  1) +  16'b11101110000111 +  ((b? e :  s3[2:2]) >=  13 <=  c[c[1:0]]); endfunction
  reg [47:0] r0 = 1;
  always @(posedge clk) begin r0[33] <=  g
      -   a; q0 <= r0 ^ d; end
  gf5_c1 #(.K(33'd8417285206)) u1 (.clk(clk), .x((k /* x */ +  r0 <<<  r0) %  h), .y(d +  d
!=  (f  |  e)), .v(q1[19:0]), .z(q1[27:20]));
  reg [31:0] m2 [0:7]; always @(posedge clk) begin if ({3'(f0(h ==  (s3 &  4'shd), f[12] >  b <<<  7)), 3'(f0(g[13:8], f[c +: 1])), c}) m2[c[2:0]] <= - r0; q2 <= m2[c[2:0]] >>> 1; end
  always @(posedge clk) begin : b3 automatic byte t3_0 = (a
+  c[3:3] ^  t5'(9'shaa)) >  (e[s3 +: 1] ~^  c %  3 ? f[a +: 1]	>>>  (32'b1101101001000000100000111011011 && 
      e) :  b); automatic logic signed [47:0] t3_1 = f0(s3 ? $signed(e):  s3 <=  g, ~|	c |  c); automatic logic [32:0] t3_2 = $unsigned(~^ c); casez (c) -2: begin t3_2 &= - (7 >>> 
      4) ^~  f
<<<  5 ~^ 	f; end 4'b0001: begin {t3_2, t3_0} &= -(~ e); {t3_1, t3_2} =  d +  {2{1'(- (h[27:18] >=  t3_2))}}; end 4'b0001: begin t3_0[5:5] *= h; t3_1 =  2'sh1; end 6: begin begin if (~& {10'(f), s3, t3_0[s3]} &  // y + z
  f[10:1]  ^~  $unsigned(b ===  g)) begin begin if (h) begin t3_0 =  {t3_2, g[a +: 3]}; end end end else begin t3_1 += (t3_0[s3] !=  9'b100100 <  (t3_0 inside {6, [2:83]})) + 
      k; t3_0[7:7] =  $unsigned(t3_0[5:1] %  /* x */ b |  c) |  t3_0; end end begin if ('h7b &&  ~ d /  1) begin case (e[1:0] + 1) 3: begin t3_1 =  PS ? (t3_1 <<<  b && 
b) %  e	:
 t3_0; end 3: begin t3_0 =  (h[28:25] >>  3) %  5 %  16; end default ; endcase end end end endcase casez (s3) 3'b?0?: begin case (c[1:0]) 2'd2: begin t3_2 =  (32'd1305445882 ~^  (a ^  e))-  (d
      <<  3 |  s3); t3_0 =  $unsigned(f)
      ? a :  {PU}; end 3'd5, 3: begin case (s3) default: begin t3_1[c[1:0] +: 3] =  f[s3 +: 2]; end 5: begin t3_1[35:34] >>= int'(| r0 >  (d <  b)) ^~  d inside {3, [3:35]} ===  d; t3_0 =
 2'sh2; end 4: begin t3_1[34] >>= (d ? PI :  c) == {10'(~| b), r0}; end endcase end 2'd0: begin case (c)  5'd9, 0: begin t3_1[35:35] = $signed(r0	~^  r0); t3_2 =  ~^  t3_2; end 5'd20, 2: begin t3_1 =  ~^ (s3 %  16); t3_1 |= ($unsigned(d) *  g || 	a -  ~ h[26:19]) &  c; end endcase t3_2[30:28] = // y + z
   a +  ~& $signed(e[a +: 2]) ? ~^ (d[6:0] ==  g) :  - {PU, t3_0[c +: 2]}; end 2'd0: begin begin t3_1 = ~| b; t3_2 =  c // y + z
  |  33'sh212efb85
^  'h2 ^~  c[1]; end begin if (& (t3_1 ? 33'shd3355aa9
:  4'(g)) <<  f) begin t3_1 += k >>  2 >  d ? ~& (g ==  g)  ? ! a :
 k[a +: 4] :  {t3_2, h, t3_0} >  r0 %  // y + z
  c[c[1:0]]; t3_0 =	 f0(b, b  <<  3); end else begin t3_2 =  ~| b; end end end default ; endcase end 3'b1?0: begin t3_1 =  (f >>> 
4  ~^  (c || 
f)) +  (h /  2 <=  t3_0)
      -  (d[5:5] -  (d ^  c)); case (e[1:0] + 1)  1: begin t3_2 =  unsigned'(r0 /  c); case ({a, b}) 1: begin t3_2 =
       PS >>>  s3  ^~  a; t3_0 >>>= & k[d[2:0] +: 4] >=  $unsigned(c); end 4: begin t3_2 += ((b inside {3, [0:25]}) >=  k)	*  t3_0[3] ? h <<  5 >>  2:  h; t3_1[46:45] =  (r0 ==  r0) >  (h[c +: 1] ||  a) <  (t3_0 <  t3_0[5:1] ^~  g[c]) /* x */ ? f[1] >=  & g[c] !=  (a ? k :  r0) :
       t3_2
!=  a; end default ; endcase end 0: begin t3_2 >>>= k >> 
      6 <  2'd1; end 0: begin begin if (5'd20) begin t3_1 -= c; end else begin t3_2 =  (t3_1 inside {7, [4:64]} ||  s3[2:1] ~^  // y + z
  h) <<  3; t3_1[1] =  (f & 
33'd8061805362) ==  (!
      '0 ~^  r0 >=  b /  16); end end begin t3_0[d[1:0] +: 1] =  b ^~  e[2:0] >>  (c[3:3] ? s3 :  s3 ===  c[2:0]); t3_0[3] =  d[6] ===  e; end end 2: begin begin if (t3_0
-  ((t3_1 ^  e[s3]) &  19 ^ 	s3[1:1])) begin t3_0 -= $signed(s3[2:1]); t3_1 += h; end end end endcase end 6: begin {t3_1, t3_2} =  k /  3
||  {r0, 1'(r0 ? s3 :  r0)}; casex ({a, b}) 2'bx1: begin t3_0 =  &
(t3_2 ^~  b &&  c[3:3]) ? (d
      ~^  2'b11) /  t3_0[6:6] |  k <=  (g inside {9, [3:75]}) :  d ~^  h <<<  9; end 2'b11: begin t3_0 =  {PS, 11'(t3_0 inside {5, [2:30]}), 4'(unsigned'(c <  11))} &  $unsigned({4'(a >>  9), b}); end 2'b01: begin t3_1[3] =  t3_1; begin t3_1[42:5] =  ^ (+ t3_1); end end -3: begin t3_2 =  byte'((s3[1:0] &&  k[39:34]) ==  d[5:2]); end default: begin begin t3_2[d[1:0] +: 2] =  ~| h ~^  r0; end end endcase end 3'b?10: begin begin if ((r0 ==  e) <<  ({8'(t3_1), g} !=  f ||  d inside {8, [5:11]})) begin t3_1[20] >>>= (t3_0 <<  9 ? r0 // y + z
  >>  7 :  8) !=  h // y + z
  &&  f; t3_2 = // y + z
   + (b ? g ? h[28:28] &  3'd5 :  t3_2 &  r0 :  '1 !=  a); end end end default: begin begin if (-	32'd3543807111) begin begin t3_0[2:2] =  + d; end t3_1 <<= ~ (d |   e); end else begin begin t3_1[39] =  ~ k ||  t3_2 <=  // y + z
  h; end end end end endcase q3 <= e <=  r0[a +: 3] ^  (s3 ? t3_0[7:6] :  t3_1) ^~ (c[c[1:0]] |  ~^ (k[14:12] ? h :
       s3)) ; end
  logic [3:0] r4 = 1;
  always @(posedge clk) begin begin begin if (d) begin begin if (c <  s3) begin r4 <=  ~& r0 ? e
:  h[27:17] <  (g
? a :  c)
&  c[3:3]; r4[1] <=  $unsigned(d); end else begin r4 <=  10; end end begin if (5'b111 +  PN) begin r4 <=  ~^ e[7:0] & (b %  5 &&  (h inside {8, [5:31]}) <  ! s3[2:1]); end else begin r4 <=  18; r4 <=  c ~^  f; end end end else begin r4 <=  33'd189917709 ~^  (4'(f0(b, r0[45:44])) ||  (s3 < 
      f) +  (s3 <<< 0)); r4[2:0] <=  {12'(b), PU}? g ^  (c &&  g) /* x */ :  s3; end end r4 <=  s3[2] ? b *  // y + z
  k ? ~  r0[45:12] :  a ^  h ? b:  a :  4'(32'sh1eb26b9d ? d :  h) <<  4; r4 <=  ~& t5'(g[11:0]) !=  d; end q4 <= r4 ; end
endmodule
