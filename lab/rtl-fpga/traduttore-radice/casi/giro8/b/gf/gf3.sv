module gf3(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [3:0] q1, output reg signed [32:0] q2, output reg [31:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input [2:0] y); reg signed [15:0] t; t = k[39:39] ^~  x +  b; begin if ((k ? {1{a}} ^~  f[c +: 3] :  ~ y ? y *  33'sh130f3bf2c // y + z
  :  h inside {4, [4:51]}) <=  ((k ? e:  b) <  (f inside {8, [0:81]}) ? 13 ? 13 <=  d :  y >>>   g[4] :  b /* x */ /  2)) begin case (s3) 4'd2, 2: begin begin if (y <  (h? 11 :  h) ? ^ (s3 >=  (t inside {2, [4:49]})) :  $unsigned($unsigned(4'd1))) begin t =  x; t[c[1:0] +: 3] <<<= - k
      ===  $signed(k) |  f	<<<  3; end else begin t =  ! (b %  4 !=  (f[9:0] /* x */ ||  t[3])); end end end -1: begin begin if (! c != 	g) begin t[d[1:0] +: 4] =  x; end else begin t -= 13; end end t <<<= (a ^  b) ==  h[d[2:0] +: 3] !=  8'shb5; end -2: begin t >>>= $signed(s3 >>  2 <  & e) >  (s3[2:2] ==  y) *  x; end default: begin case (s3)  -1: begin t =  g[13:3]; end -1: begin t -= b &&   d; end 1: begin t[15:10] =  {s3}; end 4'd0, 1: begin t[12:12] =  (c <<  5) %  /* x */ ($signed(c[0] <<<  0) >  d); end endcase end endcase end else begin begin if (! k ^~  b != 	d ~^ 
(g	|  k // y + z
  ? & b :   int'(y))) begin begin if ((b
>  (c ||  f)) >>  5 ==  (k[24:5] ? x[3:1]	!=  b :
 PS)) begin t <<= t; t |= $signed(+ t[c +: 1]) &  (+ (c |  k) ^~  (~ y ? y &  x :  g[15:5])); end else begin t[7] += (f &  s3)	/  4 ==  ! e ^~  c; end end begin if (a) begin t =  $signed(e) -  ((t +  s3 |  a)	>>>  3); t[3] =  ~ {2{PU}} %  1; end end end end begin if (e[1:1] ? f <=  x :  PI != 	{5'(c), c}) begin t *= a inside {2, [3:79]}; casez ({a, b}) 2'b10: begin t *= {h, PU, PS}; end -1: begin t =  t &  f; end 3'd2, 1: begin t[11:8] =  9'(d) >>>  d[7:4] <<  7; end 2'b11: begin t[2:0] =  ~ (({1'(y), PU, k} ||  16'b1111011100100110 *  h) *  ($unsigned(x[2:0]) %  8)); end default: begin t =  (^ // y + z
  e ^  (t &&  h[16:16]) ? k inside {2, [0:80]}:  y) <  d[a +: 4]; t =  signed'(f + h); end endcase end end end end t =  {2{PU}} ^  |c[2:0] > 
e; t[14] =  c[3:2] <<  5 <=  x; if (b inside {5, [3:71]}) return e >=  33'b11001011110100010100011010110011; return t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[d[2:0]][15:0] <= g[d[3:0]]; if (b) m0[d[2:0]][31:16] <= 8; end q0 <= m0[s3] * d; end
  always @(posedge clk) begin : b1 automatic shortint t1_0 = b
%  5; begin t1_0[10] =  t1_0 %  b; casez (s3) 3'b010: begin t1_0 =  d
      >  s3 ? 0 >>  a ? a /* x */ :  PU :
       ((d[s3] ? f :  h) ^~  9'b101100100 > 
      c) -  5'sh4; end 3'b?11: begin begin if (f) begin t1_0 =  g[15:14] <  h; end else begin t1_0[d[1:0] +: 3] += $unsigned((t1_0[9] ? a :  1'd0) *  b); end end end 3'b001: begin t1_0[14:12] -= (f -  k[25]) /  4 ^~  1'sh0 ^  s3; t1_0 =  {s3, PS}; end 4'd10, 1: begin t1_0 = /* x */  d // y + z
  ? e[6:5] // y + z
  :  ~& e; case (c) -1: begin t1_0 =  b *  c !=  d | 	{h}; end -2: begin t1_0 =  e inside {1, [3:28]}; end 4'd2: begin t1_0 =   (b +  h+  (t1_0 ~^  9'd235)) /  8 ^  k; t1_0 *= unsigned'(f <<<  5); end endcase end default ; endcase end t1_0 <<<= ((b ? c :  b) ||  a) &  {k[19], PS, h} |  (8'd19 *  t1_0 ||  f) >>>  7; begin if (k) begin begin if (f) begin casex (c[1:0])  3: begin t1_0 =  d; end 2'b0?: begin t1_0[12:12] =  d >>>  $signed(g); t1_0 =
 h ||  g; end 2'b?0: begin t1_0 =  unsigned'(a -  (h ^  t1_0) !=  (t1_0 |  h) *  c); t1_0 -= - a |  b <<<  7; end endcase end else begin casex (c) 4'b101?: begin t1_0[7:0] =  (PN >>>  s3)  - 
~& t1_0[c]; end 4'b1101: begin t1_0[0] *= g /* x */ <=  c ^  33'sh1a231b72; end 5'd31, 1: begin t1_0 =  g; t1_0 =  (s3 ~^  {b, b, e[7:6]}) /  k; end 5'd3, 2: begin t1_0 =  t1_0  >  (f &  c < 11 >=  $signed('h1)); end default: begin t1_0[2:2] <<<= g	>>> 
7; t1_0 =  $unsigned(+ f *  h) <<<  9; end endcase end end begin if (int'(t1_0 inside {3, [0:42]})
      ? 10 :  k[35:26]) begin begin if (20'(k[31]
      ~^  e)) begin t1_0[13:7] =  & d[3:0] <<<  1 <=  h; t1_0 =  ({s3, PU} -  e[2]) /  /* x */ 8 <<< 
      3'sh6; end else begin t1_0 =  c[c[1:0]]; end end end else begin begin if (h) begin t1_0[6] =  c[1:0]; end else begin t1_0[13:13] <<<= (g[5:4] >>  {b, c} &  ((0 ? 1'd0 :  a) ^  f)) <  f; t1_0 =  t1_0; end end t1_0[14:10] =
 d>=  e &&  a; end end end else begin t1_0[14:13] >>= g ? b /* x */ :  f; end end q1 <= - 8'd151 ; end
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin m2[g[10:8]][3:0] <= {PS, g[s3 +: 1], s3}; q2 <= m2[c[2:0]] ; end
  integer r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else begin if (^(-  e ? k[23] inside {6, [4:36]} // y + z
  :  e <  h)) begin casez (d[7:5]) 3'b101: begin r3 <=  f; r3[24:3] <=  h /  1 &&  ^ (1'd1 ? f :  c); end 3'b11?: begin begin r3 <= /* x */  (g >>>  b <  (f ||   b)) %  h; r3[16:11] <=  $unsigned(10); end begin if (d /  3) begin r3 <= // y + z
   {g}; end else begin r3[31:31] <=  {4{a}}; r3 <=  h *  | 'h5f == 
      k ? d / ((g ^  b) >>   2)
: a >=  f0(f[1] >>  5, b); end end end 4'd9, 0: begin begin if (k <<<   0) begin r3[29:24] <=  k[27:15]; r3 <=  ~&  {c} ===  k; end else begin r3 <=  & (h inside {6, [3:89]}) /* x */ !=  g; r3 <=  h >> 
      8'sh23 >>>  1; end end r3 <=	 f[s3 +: 1] inside {1, [3:25]} &&  f0(h, (b ||   4'b111) <<  4); end default: begin r3 <=  (b ~^  d) &  d &&  ~| /* x */ g[a +: 4]; end endcase begin if (d *  h %  16 <<<  9) begin r3[27:25] <=  f0((d ? 4'b1 :  c[3:2]) !=  f[10:7], s3[1:1] ==  k) ==  ~^ $unsigned(s3) >>>  (d[a +: 4] inside {9, [3:33]}); end else begin casex ({a, b}) 2'b01: begin r3 <=  3'd5 >>  h <=  a; end 2'b?x: begin r3 <= // y + z
   $unsigned(11); end 3'd4, 0: begin r3[19:8] <= d &&  20 &  (h ==  a &  // y + z
  {1{s3}}); r3 <=
       $unsigned(c) ===  e &  ! (20'(c) <  (h[20:16] ^~  g)); end endcase r3 <=  $unsigned(('hb0 ? d[s3] : 18) %  2 <<  9); end end end else begin casez ({a, b}) 2'b??: begin r3 <= /* x */  {PS, PU, b}; end 2'b0?: begin r3 <=  $signed(a); end 2'b0?: begin begin if (a +  (d /  5 /* x */ >  19) |  (a -  c[2:1] ^  s3) %  7) begin r3[7] <=  {6'(b), PU, d[5]} >> 
(4'd2 >  b) > 
~& s3 |  (| d[6:6]  ||  k +  3); end else begin r3 <=  (k !=  c)	<  d[c[2:0]]; r3[22] <=  c *  (s3[2:2] + 
      ({k[a +: 3], e, g} <=  ! b)); end end end default: begin begin r3 <=	 4'd2 ? ~& (2 -  f[12:11]) :  2; r3[4] <=  (d |  k) <<  8 <<<  7; r3 <=  a ^  c; end begin if (a) begin r3[28:19] <=  c; r3[30] <=  ~& {1'(PI -  e), 5'(a), g}; end end end endcase end end
  always @(posedge clk) q3 <= r3;
  always @(posedge clk) begin : b4 automatic bit signed [9:0] t4_0 = c; begin if ((13 ? c :  k[4:1] >>  g) +  (s3 +  c) >  d) begin begin if ({k, h}) begin t4_0[5:5] =  s3[1:0]*  (a  ===  a)  ~^  (33'd3912289748 >  g <=  ~ s3 |  r3); t4_0[4:4] =  | c ~^  ((g ~^  h) +  (r3 << 	9))
*  r3; end else begin begin if (((4'd3 >  s3 ? a :  t4_0) ? '1 :  ~& e) *  (h >= 
f[11])) begin t4_0[2:2] =  f >>  /* x */ ~^ /* x */ (8'sh62 -  g)
      +  19; end end casex (d[7:5]) 4'd0, 1: begin t4_0 =  k <<  3 > 
      (f0(b, d[5:4]) >  a) -  ($unsigned(e) ^  k); t4_0[6:6] &= $signed(~| (f ? d ? a :  d :  t4_0)); end 4'd4, 2: begin t4_0 =  (g ^~  g) <=  {10'(k	<=  s3), a, PU} &&  c; end 3'b?x?: begin t4_0 <<= ~& r3[29:26]; t4_0 += e ^  d; end default ; endcase end end end end t4_0 >>>= ^ (f[a +: 3] ^  ~| $unsigned(c[3:3])); t4_0[8:6] *= ((0 ? 33'b111100001101100001010111111101>>>  r3 :  t4_0) ==  {k})/  8; begin if (e[5:5]) begin begin t4_0[9:1] =  -
      k <<<  9 ? g[a +: 3] ==  b ===  unsigned'(b ~^  h[23]) : // y + z
   h inside {5, [5:7]}; casex (c[1:0]) 2'd0: begin t4_0[7:7] = // y + z
   (e[7:3] /* x */ ? g[12:7] :  c) <  1'sh0 <  e[a +: 1] ? (e  %  3 ||  e[6:6] <<<  8) ^  (~& b ^  {k, a}) :  $signed('hc6) ? ~& (t4_0 <<<  6) :  c; end 2'b11: begin t4_0 =  20'(c[0]) *  int'(s3); end 2'b??: begin t4_0 =  ({2{b}} &&  (33'd1169952856 ? t4_0[8] :  a)) ^~  t4_0
      ==  t4_0[s3 +: 4]; end 2'b?1: begin t4_0 =  ^ g[c] && 
b inside {2, [2:11]} ? ~ (! t4_0[5:2]) ^  d :  $unsigned(c[2:2]) >=  c; end endcase end t4_0[8:8] <<= $unsigned(a ? t4_0 >  g  :  $unsigned(b)) ===  (t4_0 ==  d ==  r3); end else begin t4_0[d[1:0] +: 2] =  (e ? s3 ^~  r3	:  k[21:19]) <<  9; end end q4 <= r3 >>>  0 ; end
endmodule
