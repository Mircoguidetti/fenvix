module gf2050(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [7:0] q1, output [31:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = d ^~  h? x[c[1:0]] >>>  4 : x <  k[c +: 2] &  k[25:16]; t[8:4] = // y + z
   b ^  ('0 ? c ^~  x :  g); casex (c[1:0]) 2'b??: begin t <<= k[33:26] *  s3; end 2'b01: begin begin if ((byte'(h) >>>  1) -  $signed(b)) begin t[0] <<<= t ^  $unsigned(f[s3 +: 3]); end end end default: begin t =  & e; end endcase f0 = k >  x[3:3] |  t&  | 32'd197083100; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [32:0] t0_0 = {h, PU, PU}; automatic int t0_1 = | (g[8:3] |  ! a); automatic logic signed [2:0] t0_2 = e &  ! (b <  a); t0_0 =  (t0_2 ? $signed(t0_1) :  h) ? t0_0 &  c[c[1:0]] :  +
t0_1; begin if (g) begin case (e[1:0] + 1) default: begin casex (s3) 3'b?0x: begin t0_0 >>= (b &  (d[2:2] ? PS :  s3)) >  (g[7:4]  |  // y + z
  signed'(c[c[1:0]])); t0_1 = // y + z
   (g[15:13] !=  a ? t0_2 :  d ? e : t0_1) ? g[11:4] :  d[1] *  + t0_2[1]; end 5: begin t0_2[2:0] =  t0_0 /* x */ ==  t0_2; t0_0[31:26] &= ((c ^  c) >  k) >>  4; end endcase end 4: begin casez ({a, b}) 2'b11: begin t0_2 =  9'(g[7:7]); end 3'd4, 0: begin t0_2[1:1] =  b; end 2'b?0: begin t0_0[26:18] >>>= t0_0 >  'h72d267bc +  s3 ^~  (f ? g[c +: 3] :  s3)+ (t0_2 ||  e[6:5]); t0_2 >>>= f *  {PS}; end default: begin t0_0[c[1:0] +: 3] =
 3'b110 || 	h ~^  /* x */ 2'sh3; end endcase end 0: begin casez ({a, b}) 2'b00: begin t0_2[0:0] =  h[24:7] -  14 ===  b <<<  (9'b100110  ? d :  k); t0_0[16:12] =  k !=  a ||  ! g <=  c; end 2'b1?: begin t0_0 *= c; end default: begin t0_0 =  ~| a << 
7; end endcase begin if ($unsigned(a)) begin t0_0 -= 'h50; t0_0[29:9] =  PN *  (t0_2 >>  1  ||  t0_0); end end end 3: begin t0_1 = (h[c +: 4] -  g -  (a &&  k)) *  (12 >=  e); begin if ((s3 && 
t0_1[25:18]) >  /* x */ t0_0 // y + z
  /  4'sd5? d +  - e :  | int'('h580cf034)) begin t0_0 &= $unsigned(t0_0 -  (g[c +: 3] ^~  g[5:2])); t0_0 =  t0_1; end end end endcase casex (c[1:0]) 2'b0x: begin begin if (((e[s3 +: 2] ? 8'b10001 :  b) ? s3 :  e[7:6] ? d  :  t0_2[2:2]) ===  g[d[3:0]]) begin t0_1 =  t0_0  >>  3 |  g[15:15]; end else begin t0_0 >>= 4'(t0_0 ==  f0(f, f)); t0_0[28:21] >>= g <=  h; end end begin if (b // y + z
  !=  // y + z
  a /* x */ <<<  1) begin t0_1 &= g[2] <=  (3 <  7) ? a :  5'sh18; t0_2[0:0] =  ~^ ((b |  s3)
%  4'sd5); end else begin t0_0 =  t0_1 -  a -  d[6:6] &&  /* x */ a; end end end 2'b00: begin case (c[1:0]) -3: begin t0_0 =  (c ==  b) %  16; end 2'd0: begin t0_0[31:12] -= e ||  ^ (t0_2 ~^ 	k); end -3: begin t0_0[6] =  g <=  t0_0 ? {k, PU, h} :  f ? h :  k /  3; end 2'd1: begin t0_2 =  $signed({3{g[c]}} %   5); t0_0 =  (a // y + z
  <<<  0	^~  s3)>  d; end default ; endcase begin if (h) begin t0_1 =  (t0_2 ? b ? g[9] :  k
:  t0_0	? g[a +: 1] :  g) <<<  (t0_0 &&  k[38:38]); t0_2 =  t0_1 ^~  k ? t0_2 :  d /  1; end else begin t0_0 =  k !=  e; t0_1 =  ~& (f[12:9] ==  f); end end end 2'b11: begin t0_2[0] =  (t0_1 ? s3 :
 t0_2[2:1])
      >=  t0_2 >>  9; t0_1 =  ~| (a /* x */ >  b |   2'd1); end default ; endcase end else begin t0_1[24:18] =  f; end end t0_1[15:4] -= ~| PS ^~  $unsigned(s3[1] <<  /* x */ 5); begin if ({PS} <<  4) begin t0_1[28:19] =  8'shb5; begin if ((c ? 32'b10101001000011101000101100001001 :  t0_0) /  3'sd2 << 
('1 <=  t0_2)) begin t0_2 >>= f0(e, t0_0) ==  a <<<  0 >>>  1; t0_1 ^= e; end else begin case (c[1:0])  2: begin t0_0[27] = /* x */  t0_2 >  1'sh1; t0_2 *= PS; end 3'd3, 3: begin t0_2 ^= (s3 ? 16'b100100111010011 ? d :  e[a +: 1] :  8'd50) <= b; t0_2 =  t0_1; end 2'd2: begin t0_0 ^= {t0_2[0:0], h, g[a +: 3]}; t0_2 <<= f0(b, f >>  0) <   f0(e[5:1], k >> 5); end 7: begin t0_1[31:30] <<<= s3; t0_2 = // y + z
   a <  h ^  k; end endcase end end end else begin case (c) -2: begin begin if ((2'b11 &  t0_2 ^~  1'b0) <  (e[6] | 
      h /   5)) begin t0_1 =
       c; t0_2 &= h ===  k; end else begin t0_2 =  a / 
5'd9; t0_2 =  (&	d ? f
      ? e : /* x */  f :  e ^~  k) <<<  0; end end end 4'd15: begin t0_2 -= f; case (s3) default: begin t0_0 =  int'((c[3:3] !=  d) +  e); end -2: begin t0_1[29:26] =  & d[5:4]; t0_2 *= ~| d; end 4'd5, 2: begin t0_1 =  k <<<  c[c[1:0]]	||  t0_1 <<<  g; t0_2 -= {t0_2, b, t0_2}; end 4'd3, 0: begin t0_2 =  f0(g[12], int'(t0_1)) -  k[d[2:0] +: 2]; t0_1 =  $unsigned(d %  4'sd5 /  2); end -3: begin t0_2 =  1; t0_0 += ((g ^  e) &  f) >=  {t0_2, PS, 6'(2'd3)} <<<  3; end endcase end 1: begin case (s3) 3'd5: begin t0_1[25:20] = // y + z
   s3 >>  9; t0_1 >>>= $unsigned(s3); end -3: begin t0_1[27:13] =  a; t0_2 =  d[1]; end 3'd3: begin t0_0 =  e &  f | 	s3; end 4'd0, 2: begin t0_2 =  k; t0_2[2:2] =  9'd429 <<  5; end default: begin t0_2 =  t0_0[5] |  & k[28:24]; t0_1[13:5] =  g; end endcase end endcase t0_2[2] =
 9'(b); end end q0 <= (d[6:6] & g) <<   (t0_1 >>> 	7< 
c[0:0] <<  7) ; end
  always @(negedge clk) q1 <= (g
<=  /* x */ a)  -  d;
  wire [35:0] w2 = $signed($signed(3'd3))	-  (f[12:12] !=  16'd26689);
  assign q2 = a >>  (b ? 'h3 :
 g[11:11]) ^~  (9'b110100011 ? h *  5'sh19 :  b);
  reg signed [31:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]] <= t5'(4'd10 ~^  w2) ^  d; q3 <= m3[h[2:0]] * d; end
endmodule
