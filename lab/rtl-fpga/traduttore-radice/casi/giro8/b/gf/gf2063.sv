module gf2063_c0 #(parameter N = 1, parameter signed [5:0] K = 11) (input clk, input [7:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf2063(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [6:0] q0, output reg [32:0] q1, output reg [0:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [3:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf2063_c0 #(.K(PS)) u0 (.clk(clk), .x(a), .y({k, 8'(a ? a >=  e  :  d), PU}), .v(v0), .z(z0));
  logic [7:0] r1 = 0;
  always @(posedge clk) begin r1 <=  s3 %  2	*  (5'd22 &  e >>>  9); q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic logic signed [69:0] t2_0 = 'hd4 ? PN :  {g, r1} >>> 
4; automatic logic [7:0] t2_1 = (s3[0:0] | 
c) != 
      c ? h :  ~^ // y + z
  e; automatic logic signed [31:0] t2_2 = k[c +: 4] >>>  6; begin if (k[15:6] >>>  ('1 == 	h) ? k :  t2_2) begin case ({a, b}) -2: begin t2_1 =  ! ((g[11:2] ===  t2_1) -  (r1[c[2:0]]	<  b)); end 2'd2: begin t2_1 += {d} >  |  (t2_0 <=  // y + z
  b); begin t2_2 =  a /  5'd9; end end 3'd1, 3: begin begin if (a) begin t2_2[21:3] =  r1
      ? a ^  k >=  h[4:1] :  t2_1 ^  t2_0; t2_0[68:47] =  (h[23]
+  f ? a :  int'(e))  ==  d; end else begin t2_2 >>= r1; t2_0[56:12] = // y + z
   t2_0 <<  4; end end end 3: begin t2_1 =  h >>>  4; end endcase end end case ({a, b}) -3: begin t2_0 <<= t2_0; case ({a, b}) -1: begin begin t2_2 =  ! (& 10); t2_1 =  ~^  ((g&  /* x */ 4'd7) !=   'h61 -  // y + z
  a); t2_2[2] |= b; end begin if ($unsigned(PS)) begin t2_0[15] |= g[12] // y + z
  &  15 -  b; end end end 4: begin begin if ({3{PS}}) begin t2_0 =  k[13]; end end t2_2 =  h <<  7; end 2'd3: begin casez (e[1:0] + 1) default: begin t2_1 <<<= ~^ t2_1	>  // y + z
  (b
? g[8:1] ^  b :  h !=  t2_0); end 0: begin t2_1 =  r1[4] ? (d  >> 
9) -  (b ~^  t2_0) : /* x */  h[30:30]; t2_0 = // y + z
   4'(s3) %  5'd9; end 4: begin t2_2 += f; t2_1 = /* x */  unsigned'(a) && 
'1 // y + z
  <=  6 >=  t2_1[3]; end 2: begin t2_1[7] =  a; t2_2 |= $unsigned(e); end 1: begin t2_0[68:0] =  h[14:10]; t2_0[54:41] >>= ~ s3; end endcase end 2'd1: begin case (c[1:0]) 2'd1: begin t2_0 -= k >>  (d	<  g); t2_2 += 'h3; end 7: begin t2_1 =  {4{f}}; t2_0[44:5] >>= r1 ? '0 :  ~&(b ===  8'sh81); end 1: begin t2_0[48] =  $signed(t2_0) >>>  ((f ? t2_2 :  b) |  t2_0[67:63]); t2_2[31:31] <<<= ({b} <  $signed(5'b111)) >> 
      7; end 2: begin t2_0[67:64] =  r1; t2_1[6:2] =  t2_0; end default: begin t2_1 =  t2_2 ? t2_0[64:55] :  a; end endcase end endcase end 2'd0: begin casex ({a, b}) default: begin t2_0 =  ^ (! (d ? k :  4'd5)); begin t2_1 &= a ? s3[0:0] |  s3[2:0] :  8'd81; t2_2 =  t2_1 >  t2_2 ^~  r1[s3 +: 3] %  7 ? b <<<   8 :  t2_0; end end 2'bx0: begin begin if (int'(g ===  (t2_0 ? r1 :  k))) begin t2_2[18:18] =  c*  ^ t2_0[d[2:0] +: 4] ^~  t2_0; t2_2[22] =  {a, 5'(^ (d
      ? a :  a)), 9'(c)}; end end end 2'd2: begin case (c) 4'd7: begin t2_0 -= 8'shad // y + z
  ? r1 :
       & 'hb; t2_0 -= t2_1; end -3: begin t2_0 = // y + z
   ! s3; t2_2 =  h[30:23] <<  (a |  f); end 7: begin t2_1[6] =  $unsigned(t2_1) &&  /* x */ k; t2_2 <<= s3[1:0]; end default: begin t2_1[d[1:0] +: 3] ^= signed'(& d[6:1]); t2_2 *= c ? 15 ? t2_2[27:21]
      <  a
      :  f :  h[30:7] /  1	&&  h ^~   a; end endcase t2_2[23:8] =  (c[3:1] |  t2_0[51:20] ||  {t2_1}) <  {h, c}; end 2'b0?: begin t2_1[4] *= k[35:22]; end endcase end 2'd3: begin begin begin t2_2[17] =  33'b11110111000110111100001111011100 %  1; t2_2 =  (b &&  c[2:2]) ==  a <<  9; end end t2_0[66:31] =  t2_2[20:7] /* x */ !=  (c[0] ^  2'd1); end 3'd0, 1: begin t2_1 =  {3'(^ '1), d[a +: 2]}; end default ; endcase q2 <= -
      s3 ; end
  logic [6:0] r3 = 1;
  always @(posedge clk) begin r3 <=  ~ /* x */ k; q3 <= r3 ^ d; end
endmodule
