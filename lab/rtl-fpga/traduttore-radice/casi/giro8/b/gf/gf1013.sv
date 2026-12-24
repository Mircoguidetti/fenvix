module gf1013(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output [3:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [47:0] t0_0 = ^ (^ f); automatic logic [2:0] t0_1 = {f[7:5]} ? d[a +: 1] <<  4
:  s3 !=  b; automatic logic [15:0] t0_2 = c &&  (c &  g) <=  k; t0_2 =  s3; t0_0[44:41] =  e[0] >>  8 !=  ^ c; q0 <= e[6:4] ; end
  always @(posedge clk) begin : b1 automatic int t1_0 = s3; automatic logic [7:0] t1_1 = s3 %  7 -  d[c +: 1]; automatic logic [31:0] t1_2 = (a &&  b) * 
d ^  b; begin if ($signed(4'sh0)) begin casex (d[7:5]) 5: begin t1_2 =  (g ~^  // y + z
  t1_1) >  (k <=  k); casex (d[7:5]) 3'b001: begin t1_0 -= - ((e <=  d[s3]) / 2); end default: begin t1_0[30:11] += f[7:3] |  ~| /* x */ d ===  /* x */ {4{h[18:4]}}; t1_0[1] =	 (e <  t1_1[0])
      >>>  5; end endcase end default: begin t1_1 =  f[c +: 4] ==  (e <<<  c) -  20'(b); t1_0 =  f; end endcase begin begin if ($unsigned((a  ^~  k) >  f)) begin t1_0[28:15] =  - (- b >  s3); t1_0[d[1:0] +: 1] =  (c ^  t1_1[c +: 3])
      +  {c[c[1:0]], t1_0}; end else begin t1_2 =  (20 ^~  d[4]) /  3'sd2 ? {1{PU}} :  e ? {12'(f), PS, t1_0} :  b; end end end end else begin t1_1 =  (b	|  t1_1[7:2] <=  d) +  (PS |  d <  c); case (c[1:0]) 2'd1: begin t1_0[27] >>>= ~| $unsigned(t1_0 ||  g[15:15]); begin t1_1 =  a >>>  9; t1_2[16] += $unsigned(t1_0 ? h[31:16] :  g[15:15]); end end default: begin begin if (a) begin t1_1[1:0] =  $signed(h) && 
      h%  3'sd2; end end t1_0[31:8] = /* x */  a; end endcase end end begin if ((d >>>  /* x */ s3 |  e) ~^  b !=  b) begin begin begin t1_0 =  ((b ^~  f) !=  /* x */ 12) <<<  f[d[2:0] +: 4]; t1_1[5] = /* x */  (t1_1 ? b :  {t1_1, d[c +: 1]}) ? ^ t1_0 :  b; t1_2 =  8'b11101110 < 
8'b10110111 ? {a, b} :  b
~^   (h ||  t1_2[29:20]); end end begin t1_0 <<<= a; end end else begin case (c) 1: begin begin if ({f, c}) begin t1_1[4] =  e[0]; t1_1[0:0] =  ~ (0 == 	h); end end end 0: begin t1_2 -= f ||  c
>>  4; case ({a, b}) 2'd2: begin t1_1 *= $signed(f ||  k[c +: 4] ? {2{PU}} :  t1_2); t1_0[13:11] |= $unsigned(f ~^ 
9) ? t1_1[s3 +: 2] : // y + z
   c; end endcase end -3: begin t1_2 |= {4{PS}}; end 1: begin t1_1 >>>= b ? $signed(t1_1[d[7:5]] |  PI) :  a /  16 >>>  2; end default: begin case ({a, b}) 7: begin t1_0[31:27] &= $unsigned(3'd3) >>>  5; end endcase t1_1 >>>= d[0] ~^  k[38:38] <=  e ~^  t1_0[d[2:0] +: 3]; end endcase t1_2[29:16] >>>= t1_1[0] <=  h; end end case (c) 5'd10, 1: begin begin case (d[7:5]) 4'd14, 0: begin t1_2 =  (b +  g ? 10 :
 b ? f[s3 +: 1] : d) &&  $unsigned(e[7:5]); end 5: begin t1_0[26:6] =
       t1_0 ||  a ? t1_1 :  9'({k}); t1_0 =  ~| t1_2[30:29]; end 4'd0, 2: begin t1_2[17:7] =  ($unsigned(b) ? d[d[2:0] +: 1] :  16'sh867b) >>>  0; end 4'd6, 2: begin t1_1 <<<= $signed(t1_0) <  8'd67; t1_2 |= (h < 
c ^~  f)  <<< 
      5; end endcase t1_0[24:23] =  e <  (9'd96 ? e
      :  g) >>>  PI; case (c) 0: begin t1_0[24:23] =  k
      <=  5'b1010; end 6: begin t1_0[d[1:0] +: 4] =  t1_1[6:6]; t1_1 =  ~| 2'sh0; end 2: begin t1_2 =  ~& f; end 4'd0: begin t1_1[7:7] =  t1_1; t1_0 >>= $unsigned(f[a +: 4]); end default: begin t1_2[9] =  e[7:4]; end endcase end t1_0 =  ~ d[5:0]; end 5'd14, 3: begin t1_0[19:14] =  | k[d[2:0] +: 4]; end default: begin begin if (a) begin begin if ((h &  t1_0[6]) >>>  3 >=  h) begin t1_2 =  +  a; end end end end begin t1_2 &= d *  ((a ? b :  k[37]) ^~  /* x */ t1_2 ==  h); end end endcase begin if (f >>>  $signed(t1_1) >>  0) begin casez (d[7:5]) 3'b10?: begin t1_1 =  s3 >=  a; begin if (- (h[31:31] ^~  s3)) begin t1_1 =  {4'(t1_0[8] ^  (b ^~  d[4:1]))}; t1_0[9:5] =  {h[23:15], b}; end end end 4'd8, 3: begin t1_2 = c; end 3'b011: begin casex ({a, b}) 2'd0: begin t1_2 >>= $unsigned(- e) &  (5'd6 ^  a) /  5; t1_2 =  d; end -1: begin t1_2[c[1:0] +: 3] =  ! (h[g[4:0]] >>>  1) >  (h[20:12] &  f ^~  // y + z
  b /  7); end endcase end endcase t1_1[2] *= ~& t1_2[s3 +: 3]; end else begin t1_0 =  g; t1_2[9] =  h &&  s3 *  (PU >=  t1_1); end end q1 <= | ({t1_1[5], d[4:2], PU} <<<  e) ; end
  wire signed [2:0] w2 = {4{s3}};
  assign q2 = a >  (c >=  s3 <  c);
  reg [3:0] m3 [0:7]; always @(posedge clk) begin m3[s3] <= {w2, 4'($signed(b))} ? b : g[2] > 	c[3:1]; q3 <= m3[s3] + e; end
endmodule
