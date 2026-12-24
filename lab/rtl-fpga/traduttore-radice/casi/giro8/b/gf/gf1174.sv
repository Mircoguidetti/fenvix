module gf1174(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [32:0] q1, output reg signed [12:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= ! $signed(e) &  c; q0 <= m0[s3] + e; end
  always @(negedge clk) q1 <= {h[s3 +: 2], d[s3]} ===  (e[7:6] ? h :  'hc1) >>  8;
  always @(posedge clk) begin : b2 automatic logic signed [32:0] t2_0 = + k; automatic logic [31:0] t2_1 = ~& g /   4 ^~  (k[31] ||  e ? g :  c); automatic logic [32:0] t2_2 = (a /  5'd9 <<<  5) *  ~ (g <<<  k[c +: 1]); t2_1 &= k[d[2:0] +: 4] ^~  $signed(t2_0[16]); t2_1 =  ^ 3'b100; casex ({a, b})  2'b?1: begin begin if (f // y + z
  ||  3) begin casex (d[7:5])  3'b010: begin t2_2[25] |= (~|k /* x */ ==  (t2_0	&  t2_1[28])) +   d %  3'sd2; end 4'd3, 1: begin t2_1 =  d; end -3: begin t2_0[25] =  (a >>  t2_0 >=  t2_2) %  3'sd2; end endcase begin if ('1) begin t2_2 =  c[0:0] <  t5'(b); t2_1[23] *= h; end else begin t2_1 >>= k ? c ^  ~| b :   ~ 2'sh3; end end end else begin begin if ((f /* x */ +  g[15:15])
/  7 ? a
      ? b :  5'sh18 :  s3 ? t2_1 :  8'b10101001) begin t2_0 =  e <<  1 <<  ~^
      t2_0 /* x */ *  (t2_2 ? e :  b); end else begin t2_2 =  ~& h // y + z
  <<  (b  ? h[c +: 1] :  s3); t2_0 += a >>  6 ==  ^t2_0[d[2:0] +: 3] >>> 
      9; end end end end t2_1[27:3] =  t2_0; end 2'b1?: begin t2_0 = // y + z
   (s3 ? $unsigned(c) :  unsigned'(g[15:12])) <  f; t2_1 =  c ==  a  <  t2_1 &&  t2_0; end 2'b00: begin case ({a, b}) 2'd1: begin case ({a, b}) 3'd0, 3: begin t2_0 = c &  ($signed(8'd165) |  19); t2_2[12] |= k[s3 +: 3]; end 2'd1: begin t2_0 *= int'(f[c +: 3]); end endcase begin if (unsigned'(t2_1[22:13]) ~^  t2_2 >=  h[g[4:0]]) begin t2_1 =
       (a >  h) >>>   t2_2[24:1]
<<  6; end end end 2: begin t2_1 |= (h >>>  9) %  3'sd2; end 3'd1, 2: begin t2_2 ^= b !=  (k ? a :  '0 ==  t2_1[s3 +: 1]); end 4: begin t2_1 =   f >>>  c	/  2; end default: begin t2_0 <<<= t2_2[c +: 3] >>  9; begin if (t2_1 >=  k[15]) begin t2_2 =  (s3 >>  8 ^ 
      a) != 
      ~ s3[0] >>>  (b
      ? t2_0 :  3'd3); t2_1 =  k[s3 +: 2] >=  e; end else begin t2_1[31:26] =  t2_0; t2_2[d[1:0] +: 1] =  b; end end end endcase begin if (& (c <=  (e |  c))) begin t2_0[21:19] <<<= (1 >>>  (c[2:2]	>>  9)) -  s3[2:0] %  5'd9; end else begin t2_2[24:12] =   '0 &  $unsigned(13) ^~  ! 33'sh7f3b795e >=  // y + z
  a; end end end endcase t2_2 =  f[5]; q2 <= t2_1[20:6] >>>  7 ; end
  logic [47:0] r3;
  always @(posedge clk) begin r3 <=  h >>> 
      8; q3 <= r3 ^ d; end
endmodule
