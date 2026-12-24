module gf1138(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [3:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[s3] <= (b ==  (PS != 
      b)) <  $unsigned(c); q0 <= m0[s3] + e; end
  always @(posedge clk) begin : b1 automatic logic [0:0] t1_0 = k; automatic logic [0:0] t1_1 = ~| a ===  /* x */ s3; t1_1 =  (g[10:9] ? & 10	:  e) >>>  6; t1_1 =  | $unsigned(g) ==  h; begin if ($signed(d >  a <<<  c)) begin begin if (t1_1 ~^  {d, 7'(c)}) begin t1_0 =  - {d}; t1_0 |= b <=  ~^	b ? t1_1 ? d[5:4] :  f :  a; end else begin casez (c) 4'b0011: begin t1_0 =  (e ? t1_0 :  b) <<<  0 ? t1_1 :	 - t1_1 <<  0; end 4'b110?: begin t1_0 =  (t1_1 /* x */ ? t1_0 ? c[3] :  d[7:6] :  16) / 
16; end default: begin t1_0 |= f[s3 +: 3] >>  7; end endcase t1_1 =  h[14:11]; end end end else begin t1_1 *= (h[12] ~^  e) >>  2 ? ~&
(e !=  k)
:  3 -  s3 ? g ? 10 :  a
:  {a, s3, d[d[7:5]]}; casez (s3) 3'd7: begin t1_1 += b; t1_1 =  $unsigned({2{PU}}); end 3'b100: begin t1_1 =  {3'(a !=  k[s3 +: 4]), b}+  (d &  $signed(t1_1)); end 3'b?10: begin t1_1 =  {h[6:0]}; begin if ((t1_1 ^  33'd5672464476) +  (b !=  g) <  (e <=  e <  e +  t1_1)) begin t1_0 &= signed'(k); t1_0 =  {1{PU}}; end end end endcase end end t1_1 =  ~e; q1 <= c ; end
  always @(posedge clk) begin : b2 automatic logic signed [3:0] t2_0 = k; automatic logic signed [30:0] t2_1 = - b; t2_1 =  ~|c[c[1:0]]; t2_1 =	 (k[15:14] ||  ~|
a) >>  8; q2 <= (t2_0 <=  f ? h :  ~&
2) <  & (g[8:3] >>  2) ; end
  always @(posedge clk) begin : b3 automatic byte t3_0 = {11'(h /  // y + z
  8), d} >>  7; automatic logic signed [6:0] t3_1 = (d[6:3] ^  b) -  {s3, 9'(s3[0:0])}; automatic logic [0:0] t3_2 = (f !=  s3 /  8) >  e[d[2:0] +: 3]; case (c[1:0]) 5: begin begin t3_1[6:0] =  $signed(~^
      s3[2:2]); end begin if (c <<<  6 >>> 	3) begin case (c) default: begin t3_2 ^= h; t3_0 *= k ^~  ((5 && 
h) |  {e[6], h[21:15], PS}); end 4'd8: begin t3_2 =  t3_2 /  16 %  3; end -3: begin t3_0 =  e; end 5'd23, 1: begin t3_1[3:3] |= f[c +: 4] *  (d ~^  k) !=  b; t3_0 =  {1{t3_1}} ==  b
      ? s3 <<  0 :  {c, t3_1} !=  c; end 4'd5: begin t3_2 =  a; t3_1 =  (9 ^  c[1:1] &&  d[6:6] /  16) ===  (b &&  h); end endcase casez (d[7:5]) 6: begin t3_0[d[1:0] +: 2] -= a >=  t3_0; t3_2 += {t3_0, d[6:5], t3_2} &&  {s3}; end 3'b010: begin t3_2 *= (s3 ||  t3_1) ===  a; end 3'b110: begin t3_2 += ^ // y + z
  (h ^  a); t3_1 =  4'(f) <<<   0; end 3'b01?: begin t3_1 <<<= d ==  - /* x */ k; end default: begin t3_2 =  $signed(! e); t3_1 =  ~& (h ? h :  s3); end endcase end else begin t3_1[2] >>= unsigned'(t3_1 +  f <  2); begin if (9'b11001010 /  8) begin t3_1 += ! k; t3_0 >>>= s3; end else begin t3_0[7:7] <<= ^ (& (5 >  b)); t3_0 >>>= 8'd210; end end end end end default ; endcase t3_1 =  d; begin if (+ ({s3, t3_0} ? d[6:1] :  t3_2)) begin begin if (e) begin casex (c[1:0]) 2'b00: begin t3_1[4:0] <<<= f; end 2'bx0: begin t3_2 *= t3_0 %   2; end 2'b?x: begin t3_0 =  {t3_2}; end 2'd1: begin t3_1 =  t3_0 ? h[31:26] :  PS; t3_1 =
 a <=  ~ (k ===  9'b110111000); end endcase begin t3_1 =  k; t3_0 <<= a; end end else begin case (e[1:0] + 1) 1: begin t3_1 =  t3_1; end 2: begin t3_2 =  b; t3_0 =  3 ? (t3_1 // y + z
  &  c[3:3]) <<  0 : // y + z
   t3_0 ||  t3_0[3:3]; end default: begin t3_0[0] =  b; t3_1 >>= a <=  ~ t3_2 ? c ==  f ||   c :  t3_2; end endcase begin t3_0 += a <  t3_1[3:3] <<  (s3 &  f); t3_2 -= k[39:24] /  1 ^~  g[c]; t3_1 =  'h701af487; end end end end end q3 <= (t3_0[6:6] |  c) >>  3 ; end
endmodule
