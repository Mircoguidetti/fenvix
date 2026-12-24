module gf14(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [3:0] q1, output reg [0:0] q2, output reg signed [63:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input signed [7:0] y); reg [4:0] t; t = (e &&  k) * 
      ($unsigned(e) |  g ===  /* x */ y); t[3:2] =  ~ {b}; case (c) 2: begin begin if (e /  3 *  (|k ^~  2'sh2) // y + z
  <  y %  f) begin t =  ((k ~^  PI) +  (c <<<  4) >> 
5) %  {7'(h >> 
      (t[4:2] ? a :  d))}; end else begin casex ({a, b}) 2'b0x: begin t =  y >> 
2 >  e; end 3: begin t[4:4] =  (b ==  (h ==  s3 &&  x)) <  d; t =  {f, a, e}
      ^  (e
      ^  33'b10110001011011101100010000000001); end 2'b1?: begin t >>= e inside {3, [4:20]}; t =  {2'(f
^~  k[26:19] <=  PS <  a)}; end 2'b?0: begin t =  a !=  h // y + z
  <=  x; end endcase end end end 4'd4: begin begin if ($unsigned({x[9:4]})) begin casex ({a, b}) default: begin t >>>= & (~&
h)  ==  /* x */ ($signed(e) ? h  :  e[6]); t =  & a; end 2'd0: begin t =  ! (x[6:0] <<  19 &  x); t[4] =  k[33:33] <<  2; end 2'b10: begin t <<<= 9'({4{PS}}) >>  & {c[c[1:0]], 10'(g), x}; end endcase t =  e; end end end default ; endcase f0 = 33'd7884091655 <<<  8; endfunction
  function automatic [7:0] f1(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = {9'(d[4]), d[s3], f} ? h |  (y ==  c) <<<  0 :  {c} ===  e; t[13:6] =  (c[1:0] >>  1 ^~  c ? g[c] inside {4, [2:44]} :  16  <  y ? a	&& 
y :  d) <=  s3; t =
 + c; f1 = | (~^ s3[2:0] <<  7); endfunction
  logic signed [2:0] r0;
  always @(posedge clk) begin r0 <=  a <<<  4 >>  a ==  f >  h; q0 <= r0 + 1; end
  always @(posedge clk) begin : b1 automatic logic signed [30:0] t1_0 = g <<   (a <  k); t1_0 =  ~^ c ~^  (b ==  e) -  e ? ! a :  b !=  b; begin if (s3[0:0]) begin t1_0 =  g; t1_0[29:21] =  k[11] /  7 |  f[10:7]; end end q1 <= PU /* x */ ^  a ===  e
? ~^ k |  d ~^ c :  a ; end
  reg [30:0] w2; always @(*) begin w2 = ~ (b <<<  9 /* x */ &&  h) >>>  ((a ==  12)	>>>  9); casez (e[1:0] + 1) 1: begin w2 =  {f[12:12], r0, PS}; begin if (s3) begin case (e[1:0] + 1) 3: begin w2 &= $signed({w2, f, f} ===  // y + z
  ((g ~^  c) /* x */ &  k)); end 1: begin w2[c[1:0] +: 2] =  (f0(s3, k) |  (d[0] inside {0, [0:14]}
      |  16'sh7fb6)) -  & c; end 3: begin w2 =  a |  f; w2 += (a ||  w2[23:10]) <= w2[a +: 2]; end default: begin w2[24:17] =  | /* x */ ({4{PS}} >>>  7); end endcase end else begin w2[17:12] =  h[31:30] / 
2; w2[28:26] <<<= r0[2:0]; end end end 4: begin begin if ({f}) begin begin w2 =  a >>>  7 <  (e ~^  r0) <<<  4 &&  ~& s3 ===  w2; w2 =  '1 -  r0; end w2[c[1:0] +: 1] =  (r0 &&  {g})	*  (e <  k); end else begin w2 =  'h114d8f0 <  (signed'(w2) |  (f !=  g[d[3:0]]) >>  5); begin if ((f ^ 
      f) /  16) begin w2 |= ~^ c[0:0]; end end end end end 3: begin w2[1] =  h[5] <<<  5  /  16; end endcase end
  always @(posedge clk) q2 <= w2;
  logic [3:0] w3; always @(*) begin w3 = (0 ===  k) +  (32'd2799812678 ^  s3 /  12 ^  e); begin if ((+ (7 <<<  w3) ===  d) / 	a) begin w3[3:0] =  (~^ 'h3 >=  (w3 ^~  w3[0]) === 	c >>>  ('h73d40c7f
<  c)) <<<  4; end end begin if (a ^  // y + z
  (e[7:5] >=  f) <<<  1 >>  ((d ==  d) <<<  (r0[1:1] !=  f))) begin casez (d[7:5]) 3'b111: begin w3[1] =  g; end 3'b1??: begin casex ({a, b}) -3: begin w3 =  (b >=  w2[30:25]) *  ((r0
>>  8) %  2- 
(a ^  g %  w3)); w3[2:2] =  f0(s3 ? s3 :  r0[0], s3) >>>  /* x */ 2; end 2'bx1: begin w3 =  6 ? c[c[1:0]] ? byte'(a) :  r0 :  c; w3[2] += h; end 3'd5, 1: begin w3 =
 a /  3 ? w3 : /* x */  h[d[4:0]] >>  7 ^  h[d[2:0] +: 4] < 	w3	? 4'(d) :  ^ c; end 2'b1x: begin w3 += ~ // y + z
  k[c +: 3]	+  f1(b, 'h42) ? {PU, w3, 10'(r0 *  a !=  h <  h)}  :  f1(6, g); end default: begin w3 =  w3 &&  f0(a, r0) -  e; w3[2:2] =  f inside {1, [2:85]} ==  + s3 >>>  w3[3:3] |  ((d inside {1, [5:34]}) >>>  r0) *  k; end endcase end endcase end else begin w3 =  ~ e[4:4]; end end end
  always @(posedge clk) q3 <= w3;
  logic [32:0] r4 = 1;
  always @(posedge clk) begin case (c) 4'd10: begin begin if (b -  r0 <<  1) begin begin if ($signed(b) >=  ((g &&  1'b1) <=  e)) begin r4 <=	 {5'(w2[9:1] %  1), c, 2'(s3[2:0] ^  s3 |  k inside {3, [1:25]})}; r4[31:17] <=
       4'(g)
>>  a // y + z
  <  - c ~^  9'(9); end end r4 <=   ~ /* x */ (|(f ~^  f[a +: 1]) ===  a); end end end 5'd10, 0: begin r4 <=  f1(^  b ===  /* x */ b, (~ w2[9:0] ? a :  s3) >>> 7); casez (c[1:0]) 2'b10: begin begin if (c >>  0) begin r4[c[1:0] +: 1] <=  f; r4 <=  w2[24:18] <=  {r0}; end else begin r4[13:8] <=  e[2] |  f >=  d; r4[d[1:0] +: 4] <=  ~| (+ (~ e[6:2])); end end r4[32:30] <=  e; end 2'b11: begin r4 <=
 $unsigned(b) <<  0 ~^  (f /* x */ ? ~& 4'sh0	:  - 16'shd860) *  a; r4[31:30] <=  w3; end 2'b??: begin r4 <=  g[11:10]; end 2'b?1: begin begin if (h[14:7]) begin r4[32:29] <=  (2'sh2 ? ~^ (! h) :  r0) ||  (h[g[4:0]] ? h : /* x */  {g, 1'(k), w3[0]} <<<  0); end else begin r4 <= // y + z
   g ||  a; r4 <=  g; end end end default: begin casez (s3) 3'b10?: begin r4 <=
       e inside {7, [2:75]}; end 3'b1?0: begin r4[c[1:0] +: 1] <=  f1(w2, w3) ? e :  w2[19:0]; end 3'b?10: begin r4 <=  $unsigned(w3 ? 1'd1 :  9'd226) ? 32'sh86b89edb :  {k, r0}; end endcase end endcase end -3: begin r4 <=  (~ (d <<  g) ? 33'b111110000001101000110110000110110 ^ 
      19 ~^  f ===  c :  (a >>  6)*  (f // y + z
  >> 
      g[1:0])) ^  (! c /* x */ ? g >>>  1 :	 r0); r4 <=  ~ (k[34] ||  r0); end default: begin r4[17] <=  $unsigned(g)	>>  3; r4[14] <=  ~ 20'(11 /* x */ >  k[a +: 3]); end endcase q4 <= r4 ^ d; end
endmodule
