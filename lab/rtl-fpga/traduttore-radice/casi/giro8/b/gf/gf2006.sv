module gf2006_c3 #(parameter N = 3, parameter signed [5:0] K = -15) (input clk, input signed [3:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = x % 5;
endmodule
module gf2006(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [3:0] q1, output reg [31:0] q2, output [15:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  byte unsigned r0 = 1;
  always @(posedge clk) begin begin if (('0 ===  32'b10011110110010001000110000000101)  +  s3[0]) begin begin if (b) begin begin if ($unsigned(s3 >>>  7)) begin r0 <=  | d; end end end end begin if ((~^ /* x */ h <<<  e[6:6])  +  g) begin casex (c[1:0]) default: begin r0 <=  k[39] %  16; r0[5:5] <=  a %  3'sd2; end 2'bx1: begin r0[2:2] <= {k}; end 2'bx0: begin r0 <=  & d; end 2'b?1: begin r0[4] <=  ~| s3	>>>  1; end 2'b1?: begin r0 <= /* x */  7 >=  h[15:14]; r0 <=   k >=  (d[4] | 
f[6:2] >  a); end endcase end end end else begin r0 <=  b <=  1'd0; end end q0 <= r0 ^ d; end
  always @(negedge clk) q1 <= c;
  always @(posedge clk) begin : b2 automatic t5 t2_0 = (f ? h
      |  r0 :  PU ^~  4) ^~ 
      f[11:11] >=  s3 === 
a; automatic logic signed [69:0] t2_1 = {f, a}; case (s3) -1: begin t2_0 -= (e
^~  - 33'b11110010111010111000110010000101) &  | e; end 1: begin begin if (t2_1[a +: 3] ==  (t2_0 ? e[7:5] :
       g) ? s3 :  (b &&  s3) <  h) begin casez (c) -2: begin t2_0 =  (g	==  /* x */ t2_1) %  4; t2_1 <<= (k -  d[1:1] ~^  (g &&  d[s3])) !=  7; end 4'd11: begin t2_1 =  int'(s3); end default: begin t2_0 <<<= ~ (b <<<  9); t2_1[52:8] =  (r0 ||  (e ? k[a +: 1] : 8))  *  (f[12:4] >=  f); end endcase begin if (t2_0 /  16 <=  e <<  5 <<<  3) begin t2_0[4:4] =  {5'(s3 >>  (f[3:2] ^~  c[2])), k, b}; end else begin t2_1[67:66] =  k; t2_0 =  (g ===  f ^  t2_0) &  9'd308; end end end end casez (d[7:5]) default: begin casex (c) 4'd11: begin t2_0[1:0] =  ~^ (r0 -  18) & 
      s3; t2_1 =  | (d[5:1] >>  f) <  h; end 4'bx000: begin t2_0 |= k[s3 +: 3] <<  f
      ^  // y + z
  (b <  // y + z
  s3	~^  g[12] >>  6); end default ; endcase end -1: begin begin if ((!	e ? 10	:  b) +  '0) begin t2_1 =  t2_1[c +: 3] <<<  8 > 
$signed('h3) !=  b; t2_0[1:1] = /* x */  {PS, k}; end else begin t2_1[22] >>>= - (e[4:1] ? 7 :  r0[6:2]) >>  4; t2_1 =  $unsigned(r0); end end t2_0 =  signed'(f[12:0]) == 	k ^  d; end 3'b0?1: begin t2_0 =  f /  5'd9 >=  8'd58; end 3'b111: begin begin if (f) begin t2_0 =
       d[c[2:0]] +  (t2_0 ? s3 *  b :  33'd291383682); end else begin t2_1[28:17] =  g >> 	7; t2_1[33:15] =  d[s3 +: 2]; end end begin if (| g[8] // y + z
  <=  h) begin t2_1 =
 {PS, d}; t2_1[6:6] =  (t2_0 /* x */ &&  h)|  & (a ==  d[1]); end end end 3'b??0: begin t2_1 =  $signed(b); t2_1 =  33'b111010000000100011010010110001101 +  (e ~^   s3[1:1]) ? $signed(k ? 4 : // y + z
   f[7:4]) :  h; end endcase end -1: begin begin if (t2_1 // y + z
  <<  {11'(c)}) begin t2_0[4:3] =  a >> 	4; end end t2_1 =  (t2_1 ? g  <  e[5] :  h /  3'sd2) ~^  $unsigned(r0[c[2:0]]); end 1: begin begin if (PU ===  /* x */ h ^~ 	b) begin t2_0 =  PN -  s3
      ? 15 :  t2_0 <  t2_0 &&  t2_0[3:3]; casez (c) 4'b00?1: begin t2_1 =  (d[5:4] &  t2_1) >>  ~ a; t2_0 |= ~ (d[c[2:0]] ==  e); end 4'b???0: begin t2_1[38] <<<= int'(r0 <<  4); t2_0 &= d; end 4'b0?01: begin t2_1 &= $signed($unsigned(g) +  ~ b); end 4'b0110: begin t2_0 >>= 1'd1/  2 &  (e ? ~& g :  c[3] >>>  1); end default: begin t2_0 =  20'(f); t2_1 =
       ~ 10; end endcase end else begin t2_1 =  ~| (g[10] &  t2_0[1:1] ? $signed(17) :  c *  b); t2_1 <<= (h[20] >>  5 <  t2_0) <<  1; end end begin t2_0 =  (a |  t2_0)
<  (s3 ? h	^  33'sh1a9499367 :  g ^~  g); end end default ; endcase t2_1 -= $unsigned(e); q2 <= k >>  1 ; end
  wire [7:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf2006_c3 #(.N(8), .K(-2)) u3 (clk, {g}, f, z3, v3);
endmodule
