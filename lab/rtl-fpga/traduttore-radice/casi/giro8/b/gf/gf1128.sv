module gf1128_c1 #(parameter N = 6, parameter signed [5:0] K = -6) (input clk, input signed [3:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf1128(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output [10:0] q1, output reg [63:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [6:0] r0;
  always @(posedge clk) begin begin if ({d}) begin r0[4] <=  k; r0[3] <=  $unsigned(s3) ^~  k[c +: 2]; end else begin begin if (t5'(f[0] ? d[1] /* x */ :
       a *  c)) begin r0[2] <=  a >>>  1 >>  8; end else begin begin if ((b ^~  a ^~  k) <= 
k -  (k !=  f[c +: 2])) begin r0[5:5] <=  {PS, PS} *  e ? g[11:11] <<  1 /* x */ :  $unsigned(g ? 33'd905068296 :
       g); end else begin r0 <=  | (~^ {b, a, b}); end end case (d[7:5]) 3'd1: begin r0 <=  a; end 3'd6: begin r0 <=  (PS >=  s3) *  h; end 4: begin r0 <=  + (b	||  // y + z
  a); r0 <=  d ^~  | d - f; end 6: begin r0 <=  f; r0 <= /* x */  - '0 |  $unsigned(9'sh52); end default ; endcase end end end end q0 <= r0 ; end
  wire [7:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf1128_c1 u1 (.clk(clk), .x(s3 >>  // y + z
  2 ^~  PU), .y(~| ({4{PS}} <<  0)), .v(v1), .z(z1));
  always @(negedge clk) q2 <= (k ? e :  c) ^~  | s3 |  g[s3 +: 1];
  always @(posedge clk) begin : b3 automatic logic [69:0] t3_0 = $unsigned(s3 &  '1); automatic int t3_1 = ! (g /  5) >=  (c ===  f) // y + z
  +  (e +  f); automatic logic [0:0] t3_2 = {PU, f, PS}; t3_1 -= a ? 5'sh17/  3 :  a <  s3; case (e[1:0] + 1) 4: begin t3_0 =  $signed(t3_1[8:3] !=  f ? a :  $unsigned(d)); t3_1 >>>= g; end 3: begin casez (c) 4'b?111: begin t3_2 += e[s3 +: 2] // y + z
  >>>  (t3_0 ==  t3_0); t3_2 =  ! (t3_2 ^~  r0[3:2]) <=  t3_0 /* x */ /  5'd9; end 1: begin begin if (2) begin t3_1[3] =  unsigned'(h[25:10]) &  (e[c[2:0]] !=  d[s3] ? r0 %  5 :  t3_2 // y + z
  ? f :  r0); t3_2 =  d[5]; end else begin t3_0 *= a ===  'h0; t3_0 *= e ===  f; end end case (c) 6: begin t3_1 =  {e, c, t3_0[40:10]}; end 5'd20, 2: begin t3_2 += e >>>  8; t3_0[46:5] &= (b &  t3_2) <<< 
$unsigned(k) // y + z
  +  t3_2; end default: begin t3_1[d[1:0] +: 2] =  int'(a %  4) !=  {t3_0[55:42], c}; end endcase end 4'b?1??: begin t3_1[c[1:0] +: 3] >>= f ? h :   $signed(a) ==  f; begin if ({f, 5'(g)}) begin t3_2 =  t5'({r0}); t3_0[51] =  {PS} ^  t3_2; end else begin t3_2 =  (t3_0 >>  5 ^~ (t3_1 | 
      5'b0)) *  t3_2; t3_1 ^= t3_0 <<  9; end end end default: begin casez (c) 5'd0, 2: begin t3_1 >>= g ==  (r0 ? t3_0[35:18] :  s3) /* x */ ~^  (t3_2
^~  s3 <<  6); end default: begin t3_2 =  (t3_2 ? b :  b) <=  a ^  a; end endcase end endcase case (d[7:5]) 6: begin begin if (~& (t3_1 ? t3_2 :  t3_0) *  (3'd3	? f :  h ^~  b)) begin t3_0 -= b ^~  | (f	? a : // y + z
   f); end else begin t3_1 |= a | 
      f; end end end 2: begin t3_1 =  19 <  t3_1[24] /  4; end default ; endcase end 1: begin case (e[1:0] + 1) 3: begin begin if (19 % 
16) begin t3_0 >>= (s3 ==  d[6:5]) <<  h!=  g >  3'sh3; end end t3_2 = // y + z
   - {d, k}; end 4: begin begin if ($unsigned(e ===  t3_2 &&  h + 
h[30:28])) begin t3_0[50:37] |= g +  2'b10 /* x */ >=  (a ? r0 :  t3_2) ^~  | t3_0; end else begin t3_2 = (2 &&  c) >  h *  r0; t3_0 =  $signed(h); end end end default: begin t3_0 =  c[0] >  (t3_1 |  e) >>  9; case ({a, b}) -1: begin t3_0 <<= b &  // y + z
  t3_0; t3_2 =  t3_1; end -2: begin t3_0 =  (~| 16'sha496  ||  a) |  s3; end 3'd2, 1: begin t3_0 =  $signed(r0) ===  c[3:3]; t3_0[c[1:0] +: 2] ^= d ^~  t3_1 ~^  /* x */ signed'(a
!= 	d); end 2'd2: begin t3_1 =  h *  (7 +  g <  ~^ k[35]); t3_2 -= {s3, r0, PS}; end default: begin t3_0 += c[3:3]; t3_1[25:13] ^= t3_2 ^  (g
      &  a) /  4'sd5; end endcase end endcase t3_2 =  h >>>  (d ? s3 :  t3_0) > b; end endcase casez (e[1:0] + 1) 4: begin t3_2 -= f *  a ^  d ? s3 :  g; end 3: begin t3_1[15] -= $signed(c[2]); end 2: begin t3_2 >>>= {PU}; end default: begin t3_0[59] =
 8'd110; t3_2 =  {b, PU}; end endcase q3 <= - r0<<<  (r0 |  {2'(c), 11'(s3), t3_0[50:1]}) ; end
endmodule
