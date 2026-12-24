module gf2032(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [31:0] q1, output reg [7:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [3:0] w0; always @(*) begin w0 = ! (b ||  g[1]); begin if ((s3 <  c)
<<  d) begin w0[2:2] += w0[0:0] >>  1 || g; end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic logic signed [30:0] t1_0 = 2'b11; automatic logic [3:0] t1_1 = s3[2:2]; case (c[1:0]) 2: begin begin if (~| (17 /  3 &&  t1_1[3:3])) begin t1_1[1:0] &= 10 -  f; end else begin t1_0[28:20] *= (h[16:2] ? s3[2:2] /  3'sd2  :  w0) // y + z
  ===  + /* x */ (c[3:2]
      ===  k); end end begin if ($signed(c) <=  ((k ~^  b) >=  b)) begin t1_1 >>= ~^ (^  (f ^~  d)); t1_1 =  a||  'h2 *  /* x */ b; end else begin t1_0[28:26] += ^ b === 
t1_1; end end end 3'd7, 0: begin begin if (! 'hcc ===  t1_0 +  33'd7978241565) begin begin t1_0 =  w0 &  | c[3:2]; end case (d[7:5]) 4'd15, 1: begin t1_1 ^= 33'b100001100110110010101101110110000; end 5: begin t1_1 =  (b ? g[12:10] :  $unsigned(e)) %  8; t1_1 =  ~ (c
      ^  w0) +  ^ b; end 3'd3: begin t1_0[14] =  ~ h[2] // y + z
  <  f[6:3]; t1_1 =  5'sh8 !=  s3; end 4: begin t1_1 += ~| // y + z
  e; t1_1 =
 ^ t1_0[29:29]; end default: begin t1_0 =  b; t1_0 =  t1_0 + 
(e[7:6] <<  8); end endcase end end t1_0[23:12] >>= {PS, 1'(- e[s3 +: 4]), 8'(w0 ==  'h6c9cb92c)}; end endcase t1_1[3:2] =  g[15:15] <  f // y + z
  ? k :   h[27]; casex (e[1:0] + 1) 4: begin t1_1[3:1] =  e[5:2] <<<  6 ~^  (w0[2:2] !=  c ? a ? b : // y + z
   a : ~^ a); end 3: begin t1_1[3:0] ^= | (PI >>  8) |  k; end 1: begin t1_0 ^= h[20:8]; t1_1 = f[c +: 4] /  4; end 2: begin case ({a, b}) 2'd0: begin begin if (e %  16) begin t1_0 *= a ===  (w0 ? a :  t1_1[3] *  c[c[1:0]]); end else begin t1_1 =	 s3 !=  // y + z
  a
      <<  g <<< 
      (k[39:11]
<=  h); t1_0[26:21] =  $signed(k[c +: 1])<=  (t1_0[d[2:0] +: 2]!=  e); end end end -1: begin case (e[1:0] + 1) default ; 4: begin t1_0[18:2] =  3'd5 >>>  a; end 0: begin t1_0[d[1:0] +: 1] =  ((s3 ? 15 :  d) ^  (g ? s3:  w0[2:1])) &  (4 ? {a} :  f[12:12] ? w0 :  w0); t1_0 ^= {9'(k), c[2], k}; end endcase t1_0 =  3'd0; end -1: begin begin if ((t1_1 !=  (t1_1[1] &  b)) >>  6) begin t1_0[25:21] =  s3; end else begin t1_0[22:18] >>= g; t1_0 =  - (g ^  k[36:27]) <  (s3 // y + z
  ? PS :  s3[2]); end end t1_1[2] =  (10 ? b ==   g :	 a) -  (g[3] >>>  /* x */ 3); end default: begin begin if (((c[2:2] ? 15 : t1_1) <  (d[5:1] ? w0 :  k[36:32])) >>>  c /  3'sd2) begin t1_0[20:16] <<<= t1_1; end else begin t1_0[29:24] =  -	(f &  c); end end t1_0 =  ! $unsigned(e -  t1_1[3:3]); end endcase case ({a, b}) 5: begin t1_1[0] <<= k[d[2:0] +: 2] %  8; begin if (9'(~& (s3 // y + z
  ? t1_0 :  b))) begin t1_0[25:21] =  (e[c +: 2] |  (e ? e :   '0)) <=  t1_0 >>  8; t1_0 =  a /  16	>=  t1_0 <  ($signed(c) <  g); end end end 3'd1, 3: begin case ({a, b}) -2: begin t1_1[1:0] &= w0[3:1]; t1_0 <<= (t1_0[0] ==  c	>>>  4) -  ((k[38:5] ^  d[d[2:0] +: 2]) >>>  2'd3); end endcase end default: begin case (c) 5'd16, 1: begin t1_1 *= {4'(t1_0 ~^  b ===  k[d[2:0] +: 2]), 7'(33'sh85455a19), 5'(^ (t1_0 >>>  7))}; t1_0[29:8] =  $unsigned($signed(e[3] /* x */ ? b :  5'd19)); end 4'd13: begin t1_1 =  ~& t1_1; end -2: begin t1_1[3:2] <<<= PU; end 4'd5: begin t1_1 ^= {2'(f &  w0)}; t1_0[16:6] *= a; end default ; endcase case (c) default: begin t1_1 =  ~& w0 <=  (b ~^  /* x */ h); t1_1 = // y + z
   g >  (w0 +  'h17d2a3b0
< 
      k[c +: 1]); end 4: begin t1_1 =  $signed({PU, 2'(d[3:1] &  h), f}); end endcase end endcase end default: begin begin if (f) begin t1_0[13:8] =  ! e[d[2:0] +: 4] ~^ k; end end end endcase q1 <= t1_1 +  & (f >>  3) ; end
  reg [7:0] r2 = 1;
  always @(posedge clk) begin r2[5:4] <=  h[c +: 4] &&  ~
      (s3 ^  w0); q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic integer t3_0 = k; begin if ((2'd2 /* x */ <<<  /* x */ 6 ~^  t3_0 != 
c) ===  signed'(6 <<  7)) begin begin if ((k  <<  1) -  (8 ? h :  w0)) begin t3_0[c[1:0] +: 4] ^= (r2
& 	a) /* x */ /  4'sd5 *  a; end else begin begin if (~| c) begin t3_0[30:26] =  ^ t3_0; t3_0 =  ~& k >>>  /* x */ 9 ? t3_0 %  2
      :  k[38:36]; end end end end t3_0 ^= 4'shf; end else begin t3_0[26] ^= (r2 ? {10'(b), t3_0, 7'(f)} :  g[c])
>>>  0; t3_0[30:23] =  (e <<<  6 ? t3_0[d[4:0]] :  ^ /* x */ c) <<<  1; end end begin t3_0 = /* x */  e <=  s3; begin casex (e[1:0] + 1) 2: begin t3_0 =  ~| r2; end 3: begin t3_0 =  h; t3_0 =  (t3_0 ||  a) // y + z
  -  t3_0 - t3_0; end 2: begin t3_0 += s3
>>  7; end endcase begin t3_0 =  $signed(3) ===  (g
? k[12] *  e[6:5] :  e *  e); end end end t3_0 -= h*  1 <= 
f; t3_0[d[1:0] +: 4] ^= c /  4'sd5; q3 <= f[d[2:0] +: 2] ; end
endmodule
