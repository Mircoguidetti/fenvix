module gf1123(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output [31:0] q1, output reg [3:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [2:0] y); reg [15:0] t; t = d[d[7:5]]; begin if ((f && c) |  c) begin begin if ($signed(1 ^  x ? a :  c)) begin begin if ($unsigned(33'b11111000100111000101110101011101)) begin t = // y + z
   + (h // y + z
  !=  // y + z
  g) >>>  0; t =  (t[d[3:0]] >=  $unsigned(16)) // y + z
  -  h[29:12]; end else begin t =  f; t =   a; end end end else begin begin if (c !=  t
*  (a >>  4)) begin t =  (d ? c :  3 ~^  e) >=  (6 ==  k[16] ^  a >   d); t =  (e[4] |  b * PU) +  s3; end else begin t <<= ^ 8'b1010011; t[d[1:0] +: 4] <<= t ? h *  (t
-  b) /* x */ :  a + 	! b; end end end end t *= $unsigned(f
      >  y[1:0] ||  f
/  8); end else begin t =  'h37 >=  ! d; end end begin if (x ? & 19 :  e[6:4]) begin t = // y + z
   c[3:2] ? $unsigned(k <<  c) :  f /  5'd9; casex (c) 4'b00x?: begin t =  {s3}; casex ({a, b}) 2'b00: begin t =  $unsigned(4'd8) >  (4 !=  f)<  (c ^  k ||  16'd59859); t[10:7] ^= {PS, k[3]}; end endcase end 4'd11: begin begin if ({3{f}} |  d) begin t =  $signed(e  ===  h); end end end 4'bx?10: begin t[0] >>>= f &  b; end endcase end else begin begin if ({x, PU, PU}) begin t &= x <<<  2; end end end end t >>>= b <<<  ^ h >  a; f0 = b ||  $signed(~^	32'd339822264); endfunction
  always @(posedge clk) begin : b0 automatic byte unsigned t0_0 = h &  'h3df482dc ? k : /* x */  33'd2995108051 >=  (e ? e :  g); begin if ({1{k[32]}}<<  (c *  8'sh3 ? g[d[2:0] +: 2] <<  2 :  ^ k)) begin t0_0 =  '1; t0_0 =  1'b1; end end begin if ((t0_0	>  b) >>  1) begin t0_0[3:2] |= ~| 5; end else begin begin if (d *  + e >  1'sh0) begin t0_0 =  b &&  18; end else begin t0_0[0] =  ((k // y + z
  > 
e) >>>  4) - ('1 ? e[7:2] :  s3) /  4; end end t0_0[2] =  {PU, k}; end end t0_0[6:5] -= f <<   2; q0 <= a >  {g, PS, t0_0} ; end
  wire signed [7:0] w1 = & h[a +: 1] ==  ~^ k &  (a ? f[12:12] :  c[c[1:0]]);
  assign q1 = s3;
  reg signed [15:0] r2 = 1;
  always @(posedge clk) begin r2 <=  (8'sha1 |  f) <<  9 !=  k; q2 <= r2 + 1; end
  always @(posedge clk) begin : b3 automatic logic [6:0] t3_0 = (b ~^  // y + z
  r2[15:1]) -  ((s3 &  r2)
      !=  b); automatic logic [30:0] t3_1 = unsigned'(a /* x */ && 
h) ^  a; begin t3_1[d[1:0] +: 2] -= c <  ((d ==  h) >  PI); begin begin if (^ // y + z
  s3*  (b >=  (e[5:4] ===  15))) begin t3_0[3] += ~& t3_1[30:18]; t3_0 |= c[0]; end end t3_1 =
       (e|  {6'(b)}) *  ((9 ? a :  3) %  5'd9); case (s3) -3: begin t3_0[4] >>>= & '1; end -2: begin t3_0 >>= b; end 3: begin t3_0 =  + h[29:20]; t3_0 >>= c[3] <<  6; end 4'd1, 1: begin t3_1 <<<= c; end endcase end end casex (c[1:0]) 2'bxx: begin t3_0[4:1] =  (f[s3 +: 1] ^  (a ^~ 
      b)) <<< 	0; end 2'bxx: begin case (s3) 3: begin t3_1 =  r2[8:7]; end -2: begin t3_0 =  {w1, h}; end default: begin t3_1 =  ({4{5'(c)}} ||  byte'(g)) ^~  e	%  3'sd2 ===  '1; end endcase begin if (+ (& c)) begin begin if (a ~^  k *  (d[6:3] ^~  e[d[7:5]])) begin t3_0 = f0(e, s3) // y + z
  %  4'sd5; t3_1 =  f ^~  t3_1[15:10] &  t3_1 // y + z
  ? r2[c] :  w1 // y + z
  ^  b; end else begin t3_0 =  (t3_1[s3 +: 1] // y + z
  ? {PS, PU, 10'(r2[15:14])} :  t3_0) |  f >  r2[0] ==  s3; end end begin t3_0 = /* x */  unsigned'(k[37:29] >=  c); t3_0[6:6] =  a; end end else begin begin if (b ||  k >>>  6<=  b
      <<  w1[5:1]) begin t3_0 =  (a ? w1 *  a // y + z
  :  w1[0] /  8) % 
      3'sd2; end else begin t3_0 =
 f[d[2:0] +: 3] - 
(e[4:3] <=  (b <  1'b1)); t3_0[5] =  c <<  '1; end end t3_0 =  - h; end end end 2'b1x: begin begin if (~& b *  r2	>>>  3) begin t3_1 =  k; end end end 2'b1?: begin t3_0 <<= 32'sh9580600 <  k <<  t3_1; casez ({a, b}) 3'd0, 1: begin begin if (f0(e ^~  (d[d[2:0] +: 4] // y + z
  ? w1 :  e), f)) begin t3_0 =  (g[c] ? h[19:13] ? t3_1 :  c[3:2] :  s3 &  w1) <= 	'h6; t3_1 -= 4'(~ {2{PS}}); end end end 2'b01: begin t3_0[3:1] =  ~
(e <  d[3:2]); casex ({a, b}) 2'bxx: begin t3_0[2] =  - (e >=  t3_0) >>>  (r2 /  5 ? t3_0[6:3] :  c *  g); t3_1[27] += f0(3	+  k[39:32] ? b  :  r2[c], w1[5]); end default: begin t3_0 *= (k <=  g ~^  w1[3:2] >>>  4) ==  (s3 !=  a) /  1; end endcase end 3'd4, 3: begin t3_1 <<<= f0(d, s3) >=  k; end 3'd4, 2: begin begin if (t3_1 *  int'(d)) begin t3_0 =  (w1 >  f ? h :  PU) ? s3 <<  3
      !=  t3_0 :  {r2}; t3_1 >>= h[g[4:0]] %  1 >  (k[35:33] <=  c); end else begin t3_1 =  signed'(w1[7:3] *  (b +  d)); end end end default: begin t3_1 &= f[7:5]; end endcase end default: begin begin if (r2) begin begin t3_0 =  {d}; end end else begin casex ({a, b}) 2'b0?: begin t3_1[c[1:0] +: 4] =  (k ==  e)<<  2; t3_1[8] =  t3_1 !=  e ? w1 :  c; end default: begin t3_0 ^= | (f & 	(s3[1]^  8'd223)); t3_1 += ((t3_0 ? r2
      :  k) !=  c[3:2]) <  4'd14; end endcase end end case (s3) 4: begin t3_0 =  {w1}; begin if ((b &&  (d ? r2 : // y + z
   7)) *  e) begin t3_1[13] += {PU, 6'(b ^~  a)} <=  int'(f) %  16; t3_0 =  a >  (w1 ? '0 :  f[12:12])
      |  33'sh74aa3328; end else begin t3_0 =  {d[6:5], b} >>  5'sh1; t3_1 >>= w1 >  (d[c +: 3] &  c) ==  13 *  ^ 33'd7736469783; end end end 4'd12, 0: begin t3_0 += d[7:7] >> 
5; begin if (f ===  a) begin t3_0 =  $signed(g[c] %  16); end else begin t3_1 =  '0 |  r2 ? t3_0 :   $unsigned(h) ? '0 :  e &&  c; t3_0 =  r2; end end end default ; endcase end endcase q3 <= (c[2] >=  (k <=  s3)) // y + z
  >>>  (7 <=  {1'(w1), PS}) ; end
endmodule
