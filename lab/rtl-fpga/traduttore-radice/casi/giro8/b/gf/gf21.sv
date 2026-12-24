module gf21(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [63:0] q1, output reg signed [12:0] q2, output reg [12:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  int w0; always @(*) begin w0 = 4'(c[c[1:0]]
>>  (c[3:1] >>>  4)) |  4'b0; case (s3) 4'd10, 0: begin begin casez (c) 4'd7: begin w0 = w0 inside {3, [4:21]} ? f>>>  3 :  {PS, k, s3}; end default: begin w0 *= t5'(a <=  w0 ^  ^ (s3[2:1] !=  10)); w0 <<= PN <=   (byte'(d[a +: 4]) >=  $signed(c) >>>  $unsigned(h)); end endcase w0[0] =  b; end end 3: begin w0 =  g; casez (c) 4'd1: begin w0[18:11] <<<= $unsigned((f ? c :  16)  >  k /  b)
      !=  + (0 ? g &&  /* x */ g[c +: 3]  :  g); end 4'b00?1: begin w0[26:11] ^= (&d ~^  k) <=  a; end 4'b0??1: begin w0[9:3] >>= {PS, 9'(f)}; begin w0 =  $unsigned(! (b ^~  a <<  // y + z
  a)); end end 4'b1???: begin w0 >>>= k %  8; casez ({a, b}) 2'b?0: begin w0[10] =  h %  d; end 2'b?0: begin w0[d[1:0] +: 1] =  (e >  g) // y + z
  -  (w0[31:29] <<<  5) ^~  h[10]; w0 =
 f -  k ^~  (g  ||  c || 
      d) ||  ~ (6 /  a) <<<  (k[s3 +: 3] ^~  f); end 2'b01: begin w0 =  d; end default: begin w0 =  {b, e, g}; w0 =  g; end endcase end default: begin w0 <<<= ~^
(d -  a +  c); begin if ((7 >>  6) -  {w0, PU, s3}) begin w0 =  2'b11; end else begin w0[3] =  k; end end end endcase end -2: begin w0[d[1:0] +: 2] =  ^ (f[7:1] <<  8); end default: begin case (d[7:5]) 3'd1: begin begin w0[17:2] =
 h[s3 +: 1]; end w0[31:29] = // y + z
   $unsigned(k) -  (b !=  b) !=  w0[g[4:0]] %  s3; end default: begin begin if (-
$signed(b)) begin w0 = // y + z
   e  /  7; end else begin w0 >>>= (f[10:7] <<<   0 ? (s3[2:2] ^  g)  >  d :  b ^  f[s3 +: 2]) *  (e ? s3 :  'h2); w0 =  ^ (s3 ^~  // y + z
  s3[2]); end end casex ({a, b}) 2'b?x: begin w0[3] >>= $unsigned(c >>>  8); w0 =  {PS, 9'((d[4]
? w0[a +: 3]>>  c :  s3 /  4) ^ 	4'(w0)), PU}; end 2'b11: begin w0[29:6] =  (7
<<  2) /  ({c, PS, s3} ===  f[c +: 1]) <=  (h[31:31] |  32'd402688041); w0[29:28] =  '0 ^  $unsigned(- k) -  (8'd21 &  b ^  a); end 0: begin w0[22] =
       s3
      ? $unsigned(w0 ? f :  w0) -  6 :  $signed(f[2]
&&  c); end endcase end endcase end endcase end
  always @(posedge clk) q0 <= w0;
  logic signed [31:0] r1;
  always @(posedge clk) begin r1[20:4] <=	 ~ (e >>>  8'd106 /  8); q1 <= r1 ; end
  reg [15:0] r2;
  always @(posedge clk) begin r2 <=
       e <<   1; q2 <= r2 ; end
  always @(posedge clk) begin : b3 automatic integer t3_0 = c; automatic logic signed [32:0] t3_1 = w0 !=  c[3:2]; begin if (b >  t3_1) begin t3_1[27:14] =  (r1 !=  (r1[31:21] ? f[12] : /* x */  ! b)) <<  7; end else begin t3_0 -= w0[12:11]; end end begin if (20'(&
$signed(r2[1]))) begin begin if (b) begin case (d[7:5]) -2: begin {t3_1, t3_0} *= 'h5 >>>  7 >>> 8; end 4'd5, 3: begin t3_1 |= $unsigned(r2[s3 +: 3]); t3_1[20:12] =  f; end default: begin t3_0 <<<= s3; t3_1 =  {1{c}}; end endcase t3_0[2] =  c ||  ~ 4'(w0) <=  b; end else begin begin if ((5'd15 ||  h) /* x */ ^~  g /* x */ >>>  5 ||  f[c +: 4]) begin t3_1 <<<= e <= 
r1 <=  (d ~^  PS); t3_0 =  & w0[30:25]; end end end end t3_0 &= ! a; end else begin begin casex (s3) 3'b1?0: begin t3_0[20] =
       32'd2335732689; end 3'b?11: begin t3_0 =  2'sh2 >  ~| g[10:5]; t3_0 <<= (a ? k[37:18] :  g) ||  9; end 4'd14, 0: begin t3_1[28:9] =  {f[9:6], a}; t3_0 -= (d -  (16
      ^~  c) ^~  c[2:2])
      *  (t3_0 ? (8'd182 & 
s3) >=  h :  k[35:24] ? g :	 d); end 3'b10?: begin t3_0[22:16] =  (s3 ||  16'd28087 >=  (t3_1[c +: 4] ^~  c[0])) && 
t3_1; end default: begin t3_0 &= e; t3_1[32] =  ~^ (~& 19) ? g? t3_0[29:8] inside {2, [4:40]} :  !
b !=  {a, PU, PS} :  e[d[7:5]]; end endcase begin if ({k, PS, d}) begin t3_1[25] =  $signed(r1 ^  k) >>>  7 >  {a, s3, g}; t3_0 *= + t3_0 &  t5'(f[s3 +: 4]); end else begin t3_1[8:6] =  ~^
      (t5'(r2 ? k
      : // y + z
   h) *  5'b10010); end end end begin if (k !=  f inside {9, [0:77]}) begin t3_1[29:26] = /* x */  & (! (b >  t3_0[27:22])) !=  w0; end end end end t3_1 =  f[a +: 3]; q3 <= b  ? b :  s3[0:0] ~^  c[2] ; end
  always @(posedge clk) begin : b4 automatic logic signed [30:0] t4_0 = {h, h} ? - r1[d[2:0] +: 4] :  k[d[2:0] +: 3] -  (h[g[4:0]] ? ~& w0 /* x */ :   e); automatic logic signed [69:0] t4_1 = unsigned'(c[c[1:0]]); automatic byte t4_2 = r2; t4_1[68:67] =  (r1 ==  unsigned'(a
&  d))
      >>  $signed(b <  b); begin if (t4_1) begin t4_2[1] =  f &&  r2 /* x */ %  1; begin if (((t4_1 ==  w0) >  w0) <<  & (+ (h -  s3[2:1]))) begin begin if ((b ? !
(s3 *  a) :  k) ^~  w0 // y + z
  +  (a >=  (k ^  t4_0[a +: 4]))) begin t4_0 >>>= g inside {7, [1:11]}; end else begin t4_2[5:5] *= ((r1 >>  9 ? f :  8'sh47) ? c <<  2	:  a)  -  (b ? 16 :	 {t4_1, w0, PU}); t4_0 &= s3[2:0] +  b; end end end else begin t4_0 =  16'd6950 &&  ~& (d
      ^~   ~| h[30]); t4_0 =  - f; end end end else begin case (s3) 4'd9, 1: begin begin if (a) begin t4_0 =  &
((t4_0 ? f :  g) ~^  (1 |  k)) <  f; t4_1[11] =  ((r2 ? c : /* x */  t4_2 <= 
a) ? c ||  t4_2
/  r1[30:29] :  r1 ===  c[2:1]) /* x */ &  a; end end case ({a, b}) default: begin t4_0 =  {e[s3 +: 1], PU, 1'(b)} &&  'h4f; t4_1 =	 r1 inside {3, [5:8]} &  {12'(e !=  (t4_0 ===  r2)), PU, PS}; end 3'd2, 3: begin {t4_1, t4_2} |= r2[d[2:0] +: 2]; end endcase end 3'd7: begin {t4_1, t4_2} *= b ^~  r1 inside {7, [0:66]}; end 3'd4: begin t4_1[55:49] <<= (4'd1 ? t4_0 >=  /* x */ s3 /  32'b1101100110101110000011011011001 // y + z
  :  k[17:13] // y + z
  ^~  14) ? r1 /* x */ ==  h[12] >>>  0
      :
       - (d[7:4] <=  (d[a +: 1] |  c)); end 2: begin begin t4_2[7:7] =  (w0 ^  a) <=  'h73 ==  4'(t4_1 inside {9, [1:78]}); t4_1[13] ^= b >> 
7; end t4_2[6] <<= $signed(f <= 	d[6:4]); end default ; endcase end end t4_2 *= d -  3'd3; t4_2 ^= b; q4 <= r2[10] ; end
endmodule
