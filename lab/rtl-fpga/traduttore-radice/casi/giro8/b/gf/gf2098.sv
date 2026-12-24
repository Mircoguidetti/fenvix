module gf2098(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [0:0] q1, output reg [7:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [6:0] t0_0 = {PU, g, e[c[2:0]]}; automatic logic signed [15:0] t0_1 = f &  // y + z
  c; automatic logic [3:0] t0_2 = (b |  e[d[7:5]]) /  2; begin if ((b ? a :  t0_1) *  (t0_0  >>>   'h0) ===  t0_0) begin t0_0[3:1] <<<= t0_0; casex (e[1:0] + 1) 2: begin t0_0 =  h[13] |  ~& h; t0_1 =  t0_1[12:0] <<<  d - {s3, 9'(d)}; end endcase end else begin begin if ($signed(s3)) begin casez (c) 5'd20, 1: begin t0_2 ^= 32'sh3ecd6f99; t0_1 =  ~ h; end default ; endcase begin if (g[13]) begin t0_0 =  $unsigned(c) ^  t5'(f); t0_2 <<= (t0_0 >>>   0) /  5'd9; end end end else begin case (e[1:0] + 1) 1: begin t0_2 =  t0_0; end 0: begin t0_0 =  g
      -  (s3 &&  b)
!=  (d ~^  b ^  PN); t0_0[4] >>>= $signed(k) !=  (h ||  (a  ? d :  a)); end 4: begin t0_2[2:2] =  b <<  s3 *  f ^~  {c[c[1:0]]}; t0_1 *= h[3:0]
!=  (20 >=  d) *  e; end default: begin t0_1 -= f >=   (s3 ? a :
       k[10:6]) <  | d[0]; end endcase begin if (a) begin t0_0 =  ~^  20'(c +  PN); end else begin t0_2 += {f, PS, 11'(t0_1[15:12] &  18)} &&  'h70; end end end end t0_2 =  t0_2; end end t0_0 =  (g[s3 +: 1]
||  t0_2) // y + z
  %  16; case (e[1:0] + 1) 1: begin begin t0_2[1:1] *= 1'd1 ===  ({1{11'(k)}}
|  $signed(2'd3)); case (c[1:0]) 3'd5, 3: begin t0_0 =  g &&  k[d[2:0] +: 2] ===  a; end 0: begin t0_1[15:14] =  {3{10'(f[s3 +: 1] *   c <<  9)}}; end default ; endcase casex (c) 4'b?111: begin t0_1 =  c; end 4'b1x01: begin t0_0 =  (c ^  /* x */ (1'sh0 ? h[g[4:0]] :  e[5:5])) >>  2; t0_2 =  t0_0
      ||  d[2:1] <<<  5; end default: begin t0_2 =  f ||  k[d[2:0] +: 3] &&  $signed(g); t0_0 =  a; end endcase end end 1: begin begin t0_1[14:3] =  (c ||  e ? h :  g[c +: 1]) >>>  6; end end 3: begin begin if (^ (e |  5'sh15 >>>  1)) begin case ({a, b}) -3: begin t0_0 |= + (g[c] /  4) ? (g ? c :	 k[38]) /  1 :  3'b1 |  3'b0; end 2'd2: begin t0_0 =  t0_2; t0_1 =  e -  $signed(k[s3 +: 2] ||  t0_2); end 2'd3: begin t0_0 ^= (a &  8'd225) +  7===  f; t0_0 = (h ^~  b >>  'h1) >  /* x */ g; end 2'd1: begin t0_2 =  t0_1[c]; end default: begin t0_1 >>>= e ~^  1'd1 ^~  f <  a ? 1	%  1 :  h <<<  // y + z
  2 <<  5; end endcase end else begin begin if ($signed(t0_1 >>  8 <  (33'sh15cf4e5f2 ? 3'sh6 :  2'b0))) begin t0_1 <<= ^  9'd216 %  4'sd5 *   (k !=  (g[14:8] ^  h)); end end case (d[7:5]) 6: begin t0_0 >>= + (g[s3 +: 2] >>>  b) ? 1 :  int'(a  ? h :  d); t0_0[2] =  g[12:12]
~^  (s3 ? t0_2 :  s3) >=  f[7:3]; end 4'd5, 2: begin t0_0 =
 ~ (f[12:12] +  (g ? PS :  f)); t0_0 >>= $unsigned(b); end 3'd4: begin t0_2 =  | (t0_1 &&  (t0_0 ? t0_2 :	 f[a +: 2])); t0_2 =	 ^ (|
      10) ~^  k; end default: begin t0_1[13] >>= (a <  s3)>>  t0_2; end endcase end end end 4: begin t0_2[3:2] >>>= k ||  e; t0_2 =  t0_2[0]	-  t0_1; end default: begin begin t0_0 ^= h <<  (t0_1 == 
      s3[2:0]) !=  c; t0_1[10] =
       '0 <=  - t0_1[a +: 1]; end end endcase begin if (byte'(k) >=  t0_2 /* x */ ^~  (a ~^  10)<<<  0) begin t0_1 <<<= $unsigned(9); t0_2 =  (s3 >=  a) <<<  3 >>  6; end else begin t0_2 += & k; t0_2 =  ~ 3'b100; end end q0 <= -
(f /  1) ; end
  reg signed [7:0] r1 = 0;
  always @(posedge clk) begin r1[7:1] <= $signed(d ? d :  a) ~^ 
b % 
      1; q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic logic signed [0:0] t2_0 = a; begin if (| k[35:16]) begin begin if ({2{8'(h %  4)}}
      ^  (b ~^  d /  16)) begin t2_0 =  32'd3522119204 ===  'h4 <  (g[9:6]	>  f[4:1]); t2_0 =  (d &  $signed(k)) ==  c; end end begin casez (s3) 3'b0??: begin t2_0 >>>= (33'd2348356919 // y + z
  ||  b) >=  h[18:4]; t2_0 += + (b ? a :  2) /* x */ >  r1; end 3'b110: begin t2_0 =  a // y + z
  !=  (a ^~ 
      9); end 7: begin t2_0 += {5'(f	? f :  9'd192), e[7:7]} ~^  {t2_0, d}; t2_0 =  $unsigned(~ a ~^  f); end 3'b011: begin t2_0 <<= a <  | (k[37:33] ? g :  f); end endcase t2_0 =  c <  g; t2_0 =  ^ c[2:2]; end end else begin begin if ($unsigned(t2_0)) begin begin if (d[6]) begin t2_0 >>= a >>>  5; end else begin t2_0 =  (f ? g :  d) ^~  c>=  t2_0; t2_0 &= d[c[2:0]] ===  b; end end begin if (- {2{PS}}) begin t2_0 =
       b <<  6; end else begin t2_0 &= f <<  // y + z
  + d <<   6; end end end end t2_0 =  (e ===  0) <<<  7; end end begin case (e[1:0] + 1) 0: begin t2_0 <<= {b} /  4; end 0: begin begin if (a) begin t2_0 =  (a &  t2_0) >>> byte'(c /* x */ >=  r1); t2_0 =  f[d[2:0] +: 2] ^~  s3; end else begin t2_0 *= 8'd250; end end end default: begin casez (c[1:0]) 2'b0?: begin t2_0 &= +
r1 !=  /* x */ k; t2_0 =  k[36:28]; end default: begin t2_0 =  (h ==  d[6:6]) <<  /* x */ 3; end endcase begin if (t2_0) begin t2_0 =  'h2e4008c !=  r1[7:7] % 
      3'sd2 |  ~& (e ||  PN); t2_0 += c[3:3] +  e; end end end endcase t2_0 = /* x */  r1; end t2_0 <<= - r1 -  (h ? k[c +: 1] ^~  33'b101011110100010011000111011011010 :  a +  f); q2 <= k[34:17] %  5'd9 ; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[s3][1:0] <= PS; if (b) m3[s3][3:2] <= {k, f}; end q3 <= m3[c[2:0]] ; end
endmodule
