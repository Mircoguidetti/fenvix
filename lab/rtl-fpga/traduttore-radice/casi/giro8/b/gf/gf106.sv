module gf106_c2 #(parameter N = 2, parameter signed [5:0] K = -8) (input clk, input signed [3:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf106_c3 #(parameter N = 2, parameter signed [5:0] K = 6) (input clk, input [7:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf106(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [31:0] q1, output [10:0] q2, output [10:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [11:0] t0_0 = g >>  5; automatic integer t0_1 = s3 +  unsigned'(e) -  (PU &  k) %  2; automatic bit signed [9:0] t0_2 = h -  4'd6; t0_1[28:20] =  k &  (d ==  f&  s3[0:0] +  t0_1[g[4:0]]); casex (c[1:0]) default ; 2'b10: begin t0_2[d[1:0] +: 2] =  (t0_1 // y + z
  &&  t0_0[c +: 2]) >=  int'(a) +  {5'(a)}; end 2'b1x: begin t0_2 <<<= b; begin if ($signed(e) ===  $unsigned(t0_2)) begin begin t0_0 =  ~| {t0_2[1:0]}; end end end end 2'bx0: begin begin if (4) begin t0_0[c[1:0] +: 2] &= ^ f
      <<  (h >=  (f ===  7)); end else begin begin if (d ^  h~^  (g /* x */ ||  a)/ 	2) begin t0_2 <<<= (PS ^  1'd0 /  4'sd5) <  b; end end end end begin if ($unsigned(1 <  /* x */ b ? b :  s3 >>>  7)) begin t0_1 -= $signed(f >  (e[7] &  e)); casex (d[7:5]) 0: begin t0_1 =  {PU, e, f} /  3 ? h[d[2:0] +: 4] < 
      1'd1 -  t0_0[6:4] :  {a, d}; end 3'b11?: begin t0_1[18] =  {c} -  t0_0[a +: 1]; end -2: begin t0_1[29:29] =  f; t0_1 =  - (s3[1:1]===  10 >>>  5); end default ; endcase end else begin begin if (t0_2) begin t0_0 =  (k ? {2{d}} :   s3)|  b; end end casex (s3) 3'b?1?: begin t0_1[c[1:0] +: 2] = // y + z
   $signed((s3 -  t0_1) /* x */ *  g); end 3'bx?x: begin t0_2 =  k; end -3: begin t0_2 >>= $unsigned(h[17]) ~^  t0_0 &  t0_1 /* x */ ==  c[c[1:0]]; t0_2[5] =  t0_0 <  g /  3 ? byte'(a) ~^  d
      :	 b; end 4'd9, 2: begin t0_0[7:6] = h; end endcase end end end endcase begin if (- a >>  3 || 
      $unsigned(~ PI)) begin begin t0_1 ^= - (c |  g[14:14]) !=  h; end case (d[7:5]) 6: begin t0_1 =  $signed(t0_1) /* x */ -  s3[1:1]; t0_0 =  b *  g[15:15] ^  t0_1 >=  {g, 5'(a), PU}; end 3'd4: begin t0_2[2] |= {4{g}}; t0_2 =
 (a ? b :  d) <<<  4; end 3'd2: begin t0_0 <<= h; end 1: begin case (c[1:0]) default: begin t0_2 =  d; t0_2[5:5] <<= {PS, PU, 7'(d %  8)}
<=  (b >=  e[7:1] ~^  b); end 0: begin t0_2[6:4] =  {PS}; t0_2 =  k[28:11]; end 3'd3, 3: begin t0_1 =  (h[d[4:0]] >>> 3) *  ((1'd0 &  b) == 
(g != 
      b)); end endcase t0_1[16:10] =  (f !=  d[c +: 2]) >=  t0_1[20:8] << 
      8; end default: begin t0_1[14] =  c; end endcase end else begin casex (s3) 4'd8, 3: begin t0_2[c[1:0] +: 1] =  h; end default: begin casex (e[1:0] + 1) 2: begin t0_2 =  $signed(~ (k <  k)); end default: begin t0_1 += c %  8; t0_0 += c ? a ? t0_2 :  2'd0 // y + z
  :  (t0_1 ? a :  s3) ^~  g[c +: 1] +  t0_1; end endcase begin if ($unsigned(32'd1326093824 /  5'd9)) begin t0_1 =  (g &  d[5:1] <<<  1) >>  0; end else begin t0_2[8:7] -= h /  8 *  ({PS} &  f); t0_0 =  ! b; end end end endcase end end q0 <= t0_0[d[2:0] +: 3] ; end
  logic [0:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else casex (c[1:0]) 2'b?x: begin r1 <=	 f>>  9; r1 <=  a ^  // y + z
  d[7:6] < 
e; end 2'bxx: begin r1 <=	 ~| f; begin if (16'shd631 |  d <<<  4) begin r1 <=  {PS, a, e}; end else begin case (s3) -2: begin r1 <=
 s3; r1 <=  (g >>>  (19 ===  k[s3 +: 1])) -  (c +  g !=  e); end 0: begin r1 <=  g ? {4{g}} :  k &&  h
? a :  & h; end 3'd2: begin r1 <=  4'(g) !=  signed'(8'd162); r1 <= // y + z
   e; end default: begin r1 <=  (e/  3'sd2 !=   c[1:0]) %  // y + z
  1; r1 <=  s3 <<<  (b &&  | g); end endcase end end end 2'bxx: begin r1 <=  k *  byte'(a <=  c); begin if (d[0:0] >  c
      ^~  (f ? k :  'hfd)-   (a ~^  k)) begin r1 <=  e ===  c; casez (d[7:5])  3'b0??: begin r1 <=  (k >=  h[1:0] ? h :  f[s3 +: 1])	? $unsigned(g >>  2) :  k[c +: 2]; end 3'b??1: begin r1 <= // y + z
   $unsigned(g) ^  '0 // y + z
  / 
1; end 3'b0?0: begin r1 <=  (h ~^ g[d[3:0]])  >>>  0 |  {PS, PU}; end -3: begin r1 <=  (c
      ==  k) // y + z
  +  h; r1 <=  ((f /* x */ |  g) <= 
! b)
*  (('h2 ~^  d) >=  k[33:2]); end endcase end end end default ; endcase
  always @(posedge clk) q1 <= r1;
  wire [7:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf106_c2 #(.K(0)) u2 (.clk(clk), .x(e >   h[g[4:0]] +  c != 
k[s3 +: 3]), .y(g[13:12] >> 
8), .v(v2), .z(z2));
  wire [7:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf106_c3 #(15) u3 (clk, {6'(4 -  b), PS} <=  (1'd1 | 
      (2  ||  k)), 3'sh4 ||  ~
      (f /  1), z3, v3);
  always @(posedge clk) begin : b4 automatic logic [6:0] t4_0 = h[26:22]; begin if ({h, k} >  (int'(t4_0) ^  g !=  b)) begin t4_0 =  (s3 & 	k[33:31]) <=  b >>  3 >=  /* x */ d; end else begin t4_0[1:1] &= c; end end begin case (c[1:0]) 5: begin begin if (- $signed(c)) begin t4_0 = (c <  // y + z
  + g) /  5'd9; t4_0 =	 ~& e !=  ((e[5:1] &&  e) ===  (a !=  a)); end end end 3'd5, 3: begin casez ({a, b}) 2'b0?: begin t4_0 =  (& h[d[4:0]]	| 
d) ^  d; t4_0[6:5] =  (a ? {b, 3'(r1)}	:  d) >=  /* x */ (k <  d >>>  a); end 3'd1, 1: begin t4_0 =  $signed(e); t4_0 <<= (16'b1010000111100011 ===  d) <=   (k &&  r1)!=  (d  &  a ? 17 :  a ||  f); end default: begin t4_0 =  k |  f[10:9]; t4_0 =  c; end endcase t4_0 -= g <<  $unsigned(f); end default: begin t4_0 *= ~  d; end endcase end q4 <= {4{b}} ; end
endmodule
