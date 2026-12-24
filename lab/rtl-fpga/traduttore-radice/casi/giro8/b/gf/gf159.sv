module gf159_c1 #(parameter N = 3, parameter signed [5:0] K = 11) (input clk, input [3:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf159(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output [10:0] q1, output reg [0:0] q2, output reg [63:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic int t0_0 = (h ? h : a) >>  7  <<  0; automatic logic signed [6:0] t0_1 = g[14:13]; automatic logic [7:0] t0_2 = (b  ^  h) <<  3 <<< (h << 
      5); begin if (c[2:0] -  8 <<<  ~^ d) begin casex (e[1:0] + 1) 4: begin t0_0 =  - (e |  f[11:8]) <=  & (12 % 
8); end 3: begin case (s3) 6: begin t0_0 =  a; t0_1[5:5] |= t0_0 ? d ||  k :  e[1:1] >  a; end default: begin t0_0 =  ~ (h[25:8] >>>  5 ==  f <<  // y + z
  7); end endcase end 1: begin case (s3) 2: begin t0_1 |= $signed(b &&  e[6:5]) /  2; t0_0[c[1:0] +: 1] =  {t0_0, PU} &&  h; end 7: begin t0_0[23:3] =  g; t0_2[7:5] =  s3 <<  1; end 4'd15, 1: begin t0_0[14] = // y + z
   g; t0_2 >>>= t0_2[5:3]	>>  4; end 3: begin t0_0 =  {PS, g, d} ? t0_2
      :  k
      ~^  t0_2; t0_2[6:6] =  e; end default ; endcase end default ; endcase end else begin t0_2[5:0] =  (c ^ 
      d) >=  g ? f[12:12]  :  c[1]; t0_2 = 9'(& d	==  (k ||  t0_0)); end end case (c) 5'd31, 1: begin begin begin t0_0[29:26] <<<= (a <<<  2) %  2; t0_2 = ((b ? h[30:22] :  b) ? h <<<  3 :  e) ||  (g[14:8]
      === 	c)
      >= 
e; end end end default ; endcase q0 <= !  b <<  5 ; end
  wire [7:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf159_c1 #(21) u1 (clk, k <  ((h[s3 +: 1]  ^  h) <  {2{a}}), 9'(e >>>  f) <<<  (& s3 ? k :  16'sh1437), z1, v1);
  always @(posedge clk) begin : b2 automatic logic [69:0] t2_0 = b ~^  + byte'(k); automatic logic [11:0] t2_1 = a; t2_1 += d; begin if ((f <=  t2_1[c +: 3]) <<  9 >  t2_0) begin t2_1[9:9] =  - (&(h >>>  8)); t2_1[11:8] =  {3'('1 >  b), t2_1}; end else begin begin if ($signed(c[1:1])) begin begin t2_1[11:8] =  t2_0; t2_1[10:10] =	 3'd3 ? h[d[2:0] +: 3] ===  $unsigned(h) :  s3; t2_1 =  f; end begin if (a <<  $unsigned(t2_1 ~^  // y + z
  c)) begin t2_1[9:0] =  a *  k; t2_0[46:32] =  e; end else begin t2_1 =  + ((d -  32'shd215c632) %  3'sd2); end end end end end end q2 <= 8'b10001111 ; end
  always @(posedge clk) begin : b3 automatic logic signed [15:0] t3_0 = ~^ byte'(d); automatic logic [31:0] t3_1 = (a >  (s3 ? s3 :  f)) +  (c[2:1] -  (c[0] ? e :   k)); t3_0[15] =  b ^~  h; begin t3_1[29:28] =  (k
? k :  a +   d)<  e; case (d[7:5]) 7: begin t3_0[0] =  a ~^   s3[1] ? a /* x */ !=  a :  g[11:5]; end -2: begin t3_0[12:10] += t3_0 *  ~ f[12:11]; case (c[1:0]) 2'd2: begin t3_1 =  a; t3_1 =  s3 <<<  4; end 7: begin t3_1 =  ({t3_1, d[c[2:0]]} >>>  5) *   (c /* x */ &  (t3_0 ? s3[2:1] :  c[3:3])); t3_0 =  &	(~| g ===  c /  3); end 3'd2, 3: begin t3_0 =  (s3[0] ? f[c +: 1] :   3'sh0) <  $signed($signed(2'sh3)); t3_1[c[1:0] +: 3] =  e ^~  s3[2]; end 3'd4, 3: begin t3_0 ^= (f !=  g) >=  (g[2] ^~  $signed(t3_1)); t3_0 |= (t3_1 |  b) &  (h[18:3]^ 
t3_0[10:9] ? h ? s3[1] :  'h4 :  k ===  g); end default: begin t3_0[15:15] <<= (4'(b) ? d[7] -  9'sh1b0 :   $unsigned(c)) +  (t3_0 ~^  e) %  3'sd2; t3_1 =  ! /* x */ 16 ~^  {s3[2]} ? k :  t3_1 &  g ^~  a %  3'sd2; end endcase end 3'd6: begin begin if (signed'({PS, h, PU})) begin t3_0 =  k[17:3] &  b; end end begin if (f[c +: 3]) begin t3_1[c[1:0] +: 1] =	 h +  ({2{t3_0}} ^~  f); end else begin t3_0[5:5] =
       (& b &  d) <= 
e; t3_0 =  ! $unsigned(9'd445 >=  16'sh42fa); end end end 3'd2: begin t3_1 <<<= t3_1 /* x */ &  e[7:7]; end default ; endcase begin if (h // y + z
  |  t3_0 ? $signed(k) :  {e, 8'(5'sh17)}) begin begin if ($signed(b ? 15 :  g[7:1])) begin t3_0[15:15] =  a; t3_0 =  h; end end end else begin begin if (signed'(b >=  k[c +: 3] ===  t3_0[15:15])) begin t3_1[c[1:0] +: 1] -= c[3:0]; t3_1[25:18] += (1'sh0 &&  g[c +: 1] <<<  1) <<  7; end end begin if ((s3 ^ 	a) <  20'(~ 5'd27)) begin t3_1 =  k[20:18]; end end end end end t3_0[c[1:0] +: 1] =  'h7; q3 <= (PS /* x */ <<  d) *  // y + z
  ('hd9 ==  g) << 
      9 ; end
  reg [7:0] m4 [0:7]; always @(posedge clk) begin if ($signed($unsigned(d)) ||  $unsigned(d) ==  h[14]) m4[s3] <= {4{4'(k |  s3[1:0] &&  h)}}; q4 <= m4[s3] + e; end
endmodule
