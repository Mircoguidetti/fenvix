module gf31(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [3:0] q1, output reg [0:0] q2, output reg [63:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] r0 = 0;
  always @(posedge clk) begin begin if (| d[a +: 2]===  f[4] &&  ~ f[3]) begin case (d[7:5]) 4'd12, 1: begin begin if ((c ? s3 :  f) <=  ~& (f /* x */ /  2 +  (9'd206 ? k[s3 +: 1] :
 a))) begin r0[1:0] <=  b // y + z
  >  (c !=  e); r0[5:5] <=  a; end else begin r0 <=   s3 +  g[10:4] <  d[c +: 3]  >=  // y + z
  a; r0[6:5] <=  b /* x */ | 20'(f ? f[12:2] ? b :  a :  s3); end end begin if (c[3:1] /  (b &  'h4) &&  (f[8:6]+  16) /* x */ / 5 |  16) begin r0 <=  32'b1110100001000100101110001001010; r0 <=  (+
s3 &&  '0) >>  (c[c[1:0]] ~^  e[1:0]); end else begin r0[7:7] <=  & a >>  5 ===  h[8:7] ^~  $signed($unsigned(k)) +  (k ^~  g &  a); r0 <=  b; end end end 0: begin r0[7:3] <=  {k[34], 3'(h[25:16]), g[c +: 3]} ? (f <  h ||  16) >>>  - (s3 ===  b) :  (a <=  (s3[1:1] /* x */ ? k :  d)) <<  0; end 5: begin r0 <=  20'('h9b *  g); r0 <=  g; end 3'd0: begin r0 <=  f; end default: begin casez (d[7:5]) -1: begin r0 <=  $signed(d[6:5]
      -  k); r0 <=  g; end 3'b?0?: begin r0 <=  a ? {h[9:3]}	:  c; end default ; endcase end endcase end end q0 <= r0 ; end
  logic signed [30:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else begin begin if (c[3:3] inside {7, [1:15]}) begin r1 <=  t5'(9) ^  1'd1; end else begin begin if (r0 &&  'h6? c[c[1:0]] :  b) begin r1 <=  {8'(b // y + z
  &  'h4ce7a290 %  7 &  ^ (e *  5'b1100)), PU}; r1 <=  ^ ((~| r0[3:1] ? $signed(a) :   k) <  // y + z
  h); end else begin r1[30:14] <=  s3[0]  ^~ k; r1 <=  (h ? (f[c +: 3] ? 33'd889502933 : b) ||  g[0]	<=  k :  e[4] >=  k)
      ? f[a +: 2] :  r0 >  1'b1 * 
g ==  (d <=  k ||  c); end end end end end
  always @(posedge clk) q1 <= r1;
  logic [31:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else casex (c[1:0]) 2'b0?: begin begin begin if (f[6:3] <<  9) begin r2 <=  ((h ? d inside {3, [4:19]} :  | s3)	^~  f inside {6, [4:32]})&  r1 /  16; end else begin r2 <=  (r0 inside {7, [4:55]} ^~  PS) %  2; r2[28:3] <=  (h === c[2:2] ? a :  1'd1 !=  a) >>>  7 &&  & {9'(b ||  a)}; end end case ({a, b}) -3: begin r2 <=  c ? ~^ (11 &   e) ||  e /* x */ ~^  $unsigned(g) :  f; r2 <=  ^ (h	>  /* x */ a); end default ; endcase end end 2'd0: begin begin if (d) begin begin if (h ==  $signed(k) /* x */ <  r0) begin r2[29] <=	 $unsigned(e[7:3]); r2[26:2] <=  h ~^ 	('h4e3c899
      ? s3 :  d); end else begin r2 <=  {PS, g[0], s3}; r2 <=  b; end end r2 <=  f > 
      (a &  PS); end else begin casex (e[1:0] + 1) 0: begin r2 <=  e; r2[15:14] <=	 (r0 ||  4'd11 ||  /* x */ s3) ~^  (r1 <=  g[6]) +  (- d ^  d); end default: begin r2 <=  f[d[2:0] +: 2]; r2[22:0] <=  - ((g ~^  g[d[2:0] +: 3]) <  c) %  (a <<< 
      6); end endcase end end r2[7] <=  (d[s3] %  1 <  h ~^  b) <= 
f %  16; end 2'b1?: begin case (c[1:0]) -1: begin begin if (($signed(r0) +  b ? d // y + z
  :  t5'(c)) ? (r1[30] <  r1)-  $unsigned(h) !=  ((g[4] ? f[12:12] :  4'sh9) & 	33'b110100100011101110110111110111110) :  32'sh1ce2c5a8) begin r2 <=  ~|  g[15:15] ? c[3] :  f[11]; r2[11] <=  r1[19:9]>  e ~^  c[3:3]; end else begin r2 <=  $signed(h); r2 <= $signed(r0 | 
      s3 >>  0) <<  (s3 ^  $unsigned(c) %  2); end end r2 <=  (r0 && e inside {1, [5:43]}) >>>  5; end 3'd5, 3: begin begin if (((h |  b) ===  f[c +: 4] !=  h) >>  h) begin r2 <=  (g ===  ~| g) >>>  3 ~^  // y + z
  c; r2[25:17] <=  h; end end end default ; endcase end endcase
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = (g ? {PU, PS, r0} :  h[28:25] inside {5, [2:8]}) %  (h[19] *  ((d[7:3] <= 	a) +  {5'(k), d})); automatic logic [31:0] t3_1 = & 4 %  5; t3_0 =  {a}  ^~  s3; t3_0 =  (s3 ^ 
      1'd0) *  '0 +  r1[c +: 3]; begin if (+  (32'd3657986027 -  (r1
      >>  1))) begin begin if (k inside {0, [2:85]}) begin t3_1[22:13] =  r0 %  7; begin if (g ==  k
? 4 : /* x */  int'(r1) *  t3_0 <=  {3{h}}) begin t3_0[31:24] =
       (s3 ? h[18:14] :  | (a ? t3_0 :  a)) ? {PU} :  t3_0[22:16] inside {0, [0:20]}; end else begin t3_0 -= ~| (! c); t3_0[27:23] = // y + z
   t3_1 >>>  3 ==  (~^ r1[a +: 1] // y + z
  ==  1'b1) <=  f[8:7]; end end end end end else begin casez (d[7:5]) 3'b100: begin t3_1[25:22] =  (r1[18:4] inside {7, [3:16]}) >  d[c[2:0]] <=  (f inside {8, [4:71]}); {t3_1, t3_0} >>>= ~| h; end 3'b100: begin t3_1 *= $signed(a); end 3'd7: begin begin if ((32'd1022966722 ? 'h87 !=  r0 |  k : {b}) ? r0 &  12 :  b !=  (g ~^  r0)) begin t3_0 =  (+ b &  k) % 16 <  b; end end t3_1 >>>= ~& 1'sh1; end default: begin t3_1 =
       d[a +: 2] inside {5, [1:72]}; begin if ((k <=  a) *  ~& // y + z
  (e *  b) ||  /* x */ r0 &  r2 + 	r2) begin t3_1 =  $signed(h inside {0, [1:46]}) >  ((b ||  // y + z
  r1|| d) <  int'(f !=  1'd1)); t3_1[12] =  t3_0 %  (((a ||  a)
~^  k	>  b) >=  /* x */ 16'd6724); end end end endcase begin if ((b
      ? {PS, t3_0, t3_0} ||  d :  d[7:5]) ===  b) begin t3_0[32:14] =  e[1] >>  f; t3_1 =  d inside {2, [3:59]}; end else begin t3_1 =  {c[3:2]}; t3_0[d[1:0] +: 3] ^= $unsigned(f) ? k :  r1[29:28]*  d; end end end end begin begin if (h) begin begin if (t3_0) begin t3_1 =  & (- (f ^~  e) >  s3); end end begin if ((g[13:13] ? h :  b) +  // y + z
  $signed(h) <<<  $signed(b  ===  // y + z
  t3_0) ~^  b) begin t3_0 =  (a ^~  (d ===  s3) >>>  0) ==  k; end end end end begin if ($unsigned(r0 <<<  0 ? b // y + z
  <<<  5 :  b)) begin begin if (r2[30:26]) begin t3_0[13:3] =  ^ $signed(t3_1[s3 +: 3]) % 	t3_0; t3_1[11] =  r2 inside {6, [1:73]}; end else begin t3_0 =  r0 >>  4; t3_1[13:11] =  a ~^  e[3:2] ? 4'(t3_0 + 	b <<<  2) :  (8'sh5a -  ~& PN) %  20'(13 ? r1 // y + z
  :  f[s3 +: 4]); end end end else begin begin t3_0[23:23] = /* x */  {PU, f}; t3_0[7:6] =  r2; t3_0[d[1:0] +: 3] =
       unsigned'(& (^ 32'shd7ee2003)); end end end end q3 <= PI >>>  1 ; end
  logic [0:0] w4; always @* begin w4 = a; begin if (r1 >>>  0) begin case (c) 4'd8: begin w4 -= {g, s3} < -
k[38:32]; end 5: begin begin if ((g[c] ~^ 
11)  >>  6) begin w4 =  (s3 +   r2[c +: 3] /* x */ >>>  6) // y + z
  /  7
      - 
9'(h); w4 =  r0[4:0] ? $unsigned(b ? k :  h) +  r0 :  r2[s3 +: 4] *  g; end end end -3: begin w4 =  d[a +: 3] %  2; end 5'd14, 0: begin case (s3) -3: begin w4 =  f; end -2: begin w4 |= s3  ? ~& (! k) :  r1[24:23] /  /* x */ 3; end 4'd11, 2: begin w4 =  r1[d[2:0] +: 1]; end endcase case (e[1:0] + 1) 4: begin w4 ^= (a <<<  w4 ||  $unsigned(w4)) %  5'b1001 /  3; w4 =  ! (~^ b); end default: begin w4 &= {3{k}} <= 9'sh165 %  3; w4 =  $unsigned(5'd7) ? '0 :  g; end endcase end default: begin begin if ({r1[28:13], 5'(r1[c +: 4] &  g)}) begin w4 <<= g &  b; end else begin w4 =  b; w4 >>>= d; end end end endcase case (c[1:0]) 3'd2, 2: begin casex (e[1:0] + 1) default ; 0: begin w4 =  (d ? r0 // y + z
  :  r0) ^~  f[a +: 3] ==  r2 <<<  6; end 1: begin w4 += {PS, PU, PS}; end endcase w4 =  ! r2 >>  2; end 3: begin begin if ((20'(r2) ===  a) <<<  ((9'd106 &&  e) <=  r2[25:20] >> 
      6) !=  e inside {9, [3:9]}) begin w4 *= r2 +  9'(b); w4 =
       k[13:9]; end else begin w4 =   $unsigned(a ==  f) -  (r0 &  r0 /  k)
      >=  (16 ==   d[1:1]); w4 += 'h6	===  (w4 ===  s3[1:1] ^  c)
      ===  {f, PU, PS}; end end w4 =  f &&  'h220dea96 !=  r0; end -2: begin begin w4 =  19 ~^  f <=  (a
      ==  {w4, k}); w4 =  t5'(d inside {5, [3:83]}); end end default ; endcase end else begin begin if ({8'(c)} ? {PS} :  k[35:30]) begin case (c[1:0]) 3'd4, 0: begin w4 -= d[s3]	===  ((e !=  c) >  r1 /  c[c[1:0]]) /  (d[3:2] /* x */ /  1 // y + z
  ===  (h[a +: 4]	^  // y + z
  a)); end 6: begin w4 =  g[11:8]; w4 =  ($signed(| a)
? w4 -  f :  {c}) |  (|
(c %  5) ? w4 :  g[12:9] /* x */ ||  a !=  a); end 5: begin w4 >>= (h[0] <  c ^  b	? a :  k[s3 +: 3]) %  g; w4 =  ~^(r1 ~^  (r2[26:12] &&  6 &  k[39])); end endcase begin if (^ (^ w4)) begin w4 =  - (d	>=  s3 <=  r0)
      <=  (r1 <=  r0[2:1]); w4 |= ~| ((f |  a) *  h[19:14])	~^  f[8:2]; end else begin w4 =  s3; w4 &= w4 <<<  9; end end end else begin w4 =  r0[6:5] ? $unsigned('1 ==  r1[15:15]) &  r1 -  (r1[c +: 2] inside {1, [0:48]})
      :  c[3:3]; end end end end w4 =  r1  <  b; end
  always @(posedge clk) q4 <= w4;
endmodule
