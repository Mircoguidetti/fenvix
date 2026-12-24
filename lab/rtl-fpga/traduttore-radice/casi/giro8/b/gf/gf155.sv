module gf155(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [12:0] q1, output reg [32:0] q2, output reg signed [3:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  bit signed [9:0] w0; always @(*) begin w0 = a; w0 *= a +  0 <  (PI !=  k ===  k <=  h[19:19]); begin if ((5'sh13 !=  ~^ s3) <<<  e) begin casez ({a, b}) 2'd3: begin casez (c[1:0]) 3'd5, 2: begin w0[8] *= 'h6 %  8; w0[0] =  w0; end 7: begin w0 =  d[7:1] ? {w0, f} :  h; end default: begin w0 <<<= {k, 5'('h2)} +  (5'd12
      ? f :
 c) |  (k |  g); end endcase begin if (~&	((e[6] >= 	s3) % 
8)) begin w0[6] >>>= (e %  4 ^~  k) /* x */ &  w0; w0[7:3] &= $unsigned(h[17]); end else begin w0 = $signed(h); w0 += ! ((f[5:4] |  w0) >>  ^ a); end end end default: begin begin if (int'(4'b10 %  5)) begin w0 =  g[14:8]; end else begin w0 += byte'(s3) &  g >>>  4; w0 =  w0 %  5; end end end endcase end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic logic signed [2:0] t1_0 = & g; t1_0 <<<= b !=  w0; begin if ({2{w0}} -  a) begin case ({a, b}) default: begin t1_0[2:2] =  $unsigned(10); t1_0 |= h; end 2'd1: begin case ({a, b}) default: begin t1_0 ^= $signed(k[38:28])~^  (f ? 'h4cc81412 :  - h); end 5: begin t1_0 =  ! (f /  3); end endcase t1_0[2:0] =  c <<<  6; end 3'd3, 3: begin t1_0 =   a &&  a; t1_0[1:1] =  e[d[7:5]] ? h :  f ? e >>  g :  g; end 2'd0: begin t1_0 -= b
^  s3
%  4; end -2: begin begin if (g /  16 ||  g[12:12] < 9'd81 ? a : /* x */  (h ? h[c +: 1] :  16'b101111100) >=  b) begin t1_0 =  ~ (int'(k) |  t1_0); t1_0 =  'h43e13471; end else begin t1_0 = | c ? d >>>  2 :  d; t1_0 =  e >>  b; end end end endcase end else begin begin if (t1_0[0]) begin t1_0 *= b ? w0[s3 +: 1] ||  k :  16; begin t1_0[0] =  h	^~  w0[1]; t1_0 =  e >=  signed'(f); t1_0[1] =  f[10:10]; end end end end end begin if (w0 <=  + t1_0) begin begin if (6 ||  t1_0) begin t1_0[2:2] =  w0; end else begin t1_0 =  f !=  d <=  1; end end end else begin t1_0 ^= f; end end case ({a, b})  2'd0: begin t1_0 += 4'sh6 <=  k &  ~|(c[1:0] ^  w0[a +: 4]); case ({a, b}) 3'd1, 0: begin t1_0[1:1] &= $signed(b); begin if ($unsigned(w0)) begin t1_0 =  t1_0 // y + z
  &&  g[15:6]; t1_0 =  b /  1; end else begin t1_0 =  d % 
      1; end end end 4: begin begin if (('h78e14046 ? d :  t1_0) ? g >>>  10 :  k) begin t1_0[1] =  e[7] /  1 * 
d; t1_0 -= k; end end end default: begin t1_0 &= - (f ~^  {e, PU, s3}); casex (s3) default: begin t1_0 =  'hef ==  a; t1_0 <<<= 9'd59 <  33'd525123297; end 3'b1?x: begin t1_0 -= a >>>  8; end 4'd1, 2: begin t1_0 =  ~| ('haa <<<  4) -  $signed(0); t1_0 =  (b ? e // y + z
  :  d[3:2] % 
3'sd2) /  5'd9; end 3'b0x?: begin t1_0[2:0] |= b +  s3 *  // y + z
  e ? s3
:  ~| a; end 3'bxxx: begin t1_0 = w0[a +: 4] ~^  s3; end endcase end endcase end 2'd0: begin begin if (h) begin casez ({a, b}) 2'b11: begin t1_0 <<= t1_0  ? h : b; end 5: begin t1_0[1:0] <<<= unsigned'('h18c59c7d)
||  '0; end 2'b?1: begin t1_0 =  $unsigned($signed(d ^  k)); end 2'b?1: begin t1_0 -= (a ^~  g) <  (g <  'h19259b65) <=  (a ^  k) -  g; end default: begin t1_0 =  + ((b |  e) >>>  7); end endcase end else begin t1_0 =  ((12 ? 4'she :  c) ? 9 :  {s3, f, c}) ==  e +  '0; end end begin t1_0 =  - (a &&  c[3:2]) /  3; end end 3: begin begin t1_0 =  w0 ~^  s3
      ||  f <=  f ? d:  & t1_0; begin t1_0 =  ! t1_0; end t1_0 =   d; end t1_0 <<<= k; end endcase q1 <= b +  2'sh2 /* x */ /  7 ; end
  reg [31:0] m2 [0:7]; always @(posedge clk) begin m2[g[10:8]] <= 4'(PN) ^  w0; q2 <= m2[s3] * d; end
  reg [30:0] r3;
  always @(posedge clk) begin r3 <= (h ? w0 :  f) * s3 >=  k; q3 <= r3 ; end
  reg signed [31:0] m4 [0:7]; always @(posedge clk) begin begin if (a) m4[s3][15:0] <= s3 ==  w0	^  e[7:0]; if (b) m4[s3][31:16] <= ^ h; end q4 <= m4[c[2:0]] * d; end
endmodule
