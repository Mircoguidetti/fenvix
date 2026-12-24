module gf115_c3 #(parameter N = 4, parameter signed [5:0] K = -11) (input clk, input signed [7:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf115(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [7:0] q1, output reg [0:0] q2, output [15:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [15:0] t0_0 = b <  (k
<=  (c ^~  c)); automatic logic [3:0] t0_1 = {s3, PU, PU}; case ({a, b}) default: begin t0_0[c[1:0] +: 4] *= s3; begin if (5'sh7 >=  // y + z
  d) begin t0_1[3:3] <<= & (a !=  t0_1[1:1]); t0_1 ^= 'h3 >=  $signed(t0_1) ||  /* x */ (e[6:0] !=  a? b :  h %  3'sd2); end end end 3'd2, 0: begin begin case (d[7:5]) 3'd4: begin t0_0 =
       t0_0; end default ; endcase end casex (d[7:5]) default: begin casex ({a, b}) 2'b1?: begin t0_1[3:2] |= t0_0 /  1; t0_0[12:11] =  f  <<  c[c[1:0]] ===  $signed(c) &&  d; end default: begin t0_0 =  ~| (~ s3); t0_1 >>= c
      <<< 	5	>=  k >= 	(t0_0	&&  a) +  b; end endcase t0_0[11:5] <<= t0_1; end 4'd0, 2: begin case (c[1:0]) default: begin t0_0[c[1:0] +: 4] =  (g&  c) >>>  4 >>>  0; end 6: begin t0_1 =  a; end 3'd2, 3: begin t0_1 =  e ^  h[24:8] ? ! {3'(b), PS} :  e ~^  c; end 7: begin t0_1 =  d; t0_1 =  {8'('h1ede7bcd ^  +  g), c[2]}; end endcase begin if ((h %  4'sd5 ^  12 <=  a) <=  ({t0_1, e, PS} ? h[d[2:0] +: 1]<  a :  s3 >>>  t0_1)) begin t0_0 =  g; t0_0[8] =  t0_1 ? t0_0:  d !=  b ||  11; end else begin t0_0 <<<= f; end end end 3'b0?1: begin t0_0 =   d <  PI; begin if (f ? {2{f[5]}} :  ('h52316baa |  d) >>  9) begin t0_1 -= b; end end end 3'b?x1: begin case (s3) 3'd6: begin t0_1 <<<= f[11:8] >=  e <=  t0_0[12]; t0_0 =  PI +  (19  &  + h); end -2: begin t0_0 =
 {t0_0, 10'((f // y + z
  ? d :  t0_1[3:3]) *  c)}; t0_0 <<<= a <= a; end 3'd3: begin t0_0[12:10] =  $unsigned(h); end default: begin t0_0[c[1:0] +: 4] =  (g <<  4&  g) %  4'sd5; t0_0 =  ~ (b ? f:  t0_0) -  h /  4; end endcase end 3'b???: begin t0_1[2:2] =  $signed(f); end endcase end 1: begin t0_0 =
       (h[23:0] ? t0_0 :  16'shd028) >>>  5; casez (e[1:0] + 1) 3: begin begin t0_1 =  (f || 
~& t0_0) &&  PU / 
      2; t0_0 =  {3{s3}}; end end 4: begin t0_0 =  (d !=  b) <<<  8; t0_0[15:2] = 8 /  7 > 
      s3; end 1: begin begin if (9'b1010001
<<  // y + z
  t0_1 >>>  4'd9) begin t0_0[12:10] =  ~& k[d[2:0] +: 4] >=  t0_0[15] ^  a; end else begin t0_1 =
       $signed(s3); t0_1 >>>= (f >=  b) /  /* x */ 5 <  (k[s3 +: 4] ? t0_1
      :  c) >>>  s3; end end begin t0_1 =  t0_1 /  2 ~^  d ^~  e; end end 3: begin t0_1 =  $unsigned(f[d[2:0] +: 4]); end default ; endcase end 7: begin begin if ($unsigned(k) <<  3) begin casez (e[1:0] + 1)  1: begin t0_1[2:1] = // y + z
   s3[1:1] -  b; end 1: begin t0_1 ^= b ? & g[s3 +: 3] ? d :   g[c] :  d; end 1: begin t0_1 >>>= {t0_0[14:3]} +  {a, s3}; t0_1 ^= k ===  s3 /  5'd9; end 0: begin t0_0[0] =  (k[a +: 3]==  f) <=  (t0_0 ~^  f); t0_0 =  ! a; end endcase case ({a, b}) default: begin t0_1 =  ! (! b); end -2: begin t0_0 =  $signed(f) %  4'sd5 ? h :  2'sh1 ==  t0_0; t0_1 =  h <=  (b>  // y + z
  g) &&  ! (k // y + z
  ? 12 :  e); end 2'd3: begin t0_1 =  t0_1 >>> 5; t0_1[2:1] =  (s3 // y + z
  >=  k ~^  e) &  a; end 5: begin t0_1 = // y + z
   b &&  17; t0_0[12:5] =  ~^ (h[28:7] /* x */ *  g >=  k[s3 +: 1]); end 1: begin t0_1 &= h; end endcase end else begin case (e[1:0] + 1) 0: begin t0_0 =  - k ===  (b &&  e[4:0]); t0_1 =  c; end 1: begin t0_0[d[1:0] +: 2] =  {9'(t0_1), 9'(c)} &  /* x */ b + 
c; t0_0[15:10] =  a /* x */ >>  1; end 1: begin t0_1 *= + (h[s3 +: 3]+  k) ? b :  h ? s3[1:1] ^  g :  e // y + z
  ^  b; t0_0[12:12] =  ! (t0_1 ? 4'b11 :  t0_0) >>>  k[33:26]; end 4: begin t0_1 =  7; t0_1[0:0] =  g; end default ; endcase t0_1 =  k; end end end 3'd6, 2: begin casez (c) 4'b?0?1: begin t0_0 |= a >=  {t0_1, d[d[7:5]], t0_1}; end 4'b0110: begin t0_0[14:13] *= (b|  b %  16) // y + z
  <  d; casex ({a, b}) -3: begin t0_0 =  (a
? c :  f >=  2'd3)  <<<  8; t0_0 =  c; end 7: begin t0_1 =  PS  +  (32'd2320463549 ==  f ||  f); end 2'bx?: begin t0_1 =  (b	^  (k ? b :  k)) <=  d %  16; t0_0[12] =  c ^  s3 *  b &&  t0_0; end default: begin t0_0 |= (f >>>  g) *  (t0_1 <<<  1) ? t0_1[0] :  c; t0_1 =  (t0_0 ? k[31] ^  a :
       f) >=  ((9'b10111100 ? t0_0[14:10] :  e) ? d[4:3] :  3 >>  3); end endcase end 4'd2: begin t0_0 =  ! (c *  (a /* x */ ===  5'shc)); end 4'b01?0: begin begin if (a ? e <  e :  8'd99) begin t0_0 =  ~ (h !=  d == 	s3); t0_1 = /* x */  ~| 9'sh118; end else begin t0_0 |= ! t0_1; end end end default: begin casex ({a, b}) 2'b??: begin t0_1 &= s3 <  k; t0_0 =  $unsigned(s3[2] -  d); end endcase t0_0[d[1:0] +: 4] &= ^ t0_0[15:15]; end endcase end endcase begin t0_0 =  $unsigned(20 ^  20) ? d :  ~^ {3'(b), c}; case (s3) 7: begin begin if (t0_0) begin t0_0 =  $unsigned(b // y + z
  >>>  t0_1); t0_0[14:8] =  (s3 >>>  4) * 	c; end else begin t0_1 =  s3 !=  f %  2; t0_1 =	 b; end end end default: begin t0_0[7:7] *= ~^ {b, c}<<  9; end endcase begin begin if ((b &&  t0_1) +  5'd2) begin t0_1 =  {d, PS, 7'(e >>  /* x */ a)} !=  ~& (t0_0[14:14] !=  s3[1:0]); t0_1 -= t0_0 // y + z
  /   7 <  e; end end t0_1[3] = // y + z
   b  +  /* x */ t0_0; begin if ({d}) begin t0_0 =  ! d >=  b; end else begin t0_1[3] &= g ? g
      :  e; t0_1 >>= d[5:3] ^  4; end end end end q0 <= - ((b ~^  g[6:2]) >>>  3) ; end
  reg [31:0] m1 [0:7]; always @(posedge clk) begin if ($signed($signed(^ a))) m1[d[2:0]] <= h; q1 <= m1[c[2:0]] >>> 1; end
  logic [2:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2 <=  PU;
  always @(posedge clk) q2 <= r2;
  wire [7:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf115_c3 #(.N(3), .K(-5)) u3 (.clk(clk), .x($unsigned(s3)), .y(c +  a &  c  >>  1 &&  h), .v(v3), .z(z3));
  logic [2:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 49; else r4 <=  a |  {c[3:2], 11'(a)} *  d[3:1];
  always @(posedge clk) q4 <= r4;
endmodule
