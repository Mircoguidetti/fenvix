module gf2090_c0 #(parameter N = 9, parameter signed [5:0] K = -14) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf2090(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg signed [0:0] q1, output reg [0:0] q2, output signed [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [3:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf2090_c0 u0 (clk, e <<  3 &&  (e ? k <<  9 /* x */ :  ~^ 33'sh15f24abe7), 3'sh6
>  s3 <= 
s3[1:1] ? $unsigned(b) <<< 
k[d[2:0] +: 3] :  (8 /* x */ >  k[39:35]) +  ~& b, z0, v0);
  always @(posedge clk) begin : b1 automatic logic [47:0] t1_0 = ~ (d[6:3] *  (g +  f)); automatic integer t1_1 = 'h22 ^  (h ? {a, 11'(g[0]), 6'(s3)}
      :  k[38]); automatic logic [2:0] t1_2 = a !=  ~&	d ? h <=  f[10] : // y + z
   k; t1_0[35:27] =  b<<<  5; t1_0 =  t1_2  *  (e *  t1_1) /  4'sd5; begin if (8'd82 ? f :  t1_0 && 
      t1_2) begin begin casex (d[7:5]) 3'b10x: begin t1_2[2:1] =  a %  5'd9; t1_2[2:2] &= e // y + z
  <<  5; end default: begin t1_0[32:0] =  unsigned'(d[4:3]); t1_0 =
 (b ? c :  k) %  4'sd5; end endcase t1_0[33:23] =  ~ k -  t1_2 ^  int'(4'd2); t1_1[22:21] <<= s3 > 	16'b110110100111111; end begin casez (d[7:5]) -3: begin t1_2[0] =  | ((a ^  h[3]) >  (t1_1 >  b)); end default ; endcase end end else begin begin if (s3) begin begin if (int'({h[31:31], PU, 11'(3'sh7)} ? ~|	d :  ~& a)) begin t1_1[31:16] ^= PU <<<  9 ===  (f[s3 +: 1] ? + 5 :  b); end else begin t1_1 =  33'd8016063417 -  s3 ~^  9; end end end else begin begin if ({PS, k[a +: 4]} /* x */ ==  {a}) begin t1_1[8] =  (c <=  (f ? 13 /* x */ :  t1_2)) >>  4; end else begin t1_0[17:17] =  $signed(11); t1_1 >>= f
/  3; end end begin if (e[7:7]) begin t1_0 *= - h <<  3; t1_0 =  k <=  e[1] >=  {b, PU, PS}; end end end end t1_0[c[1:0] +: 4] &= (k ^~  /* x */ k)	>=  h[13:3]; end end begin if (g) begin case (e[1:0] + 1) default ; 4: begin begin t1_1 =  - a -  a; t1_1 <<= 14 <<  (c[3:1] >=  t1_2) ? & 15 &  {h, t1_0} :  t1_0[14:5]; t1_0[44:29] = k -  4; end end 3: begin t1_1[22:11] =  {PS}  /  4; end endcase begin if (t1_0) begin begin if (17==  e[c[2:0]] >=   (t1_2[2:2] ? t1_0 :  t1_2)) begin t1_0[21] =  16'd28839 >>  6; t1_1[c[1:0] +: 2] &= f  <<<  2; end end end end end else begin t1_0 &= 33'd3617727523 !=  h !=  b; end end q1 <= ~| t1_2 &&  b // y + z
  ? 8'd153 >>>  1 :  a *  s3 ; end
  reg signed [32:0] w2; always_comb begin w2 = g; case (s3) default ; 6: begin begin if (b) begin w2 *= ~|
(f ^  b) &&  g >= 
(s3 &  g[6:5]); end else begin w2 &= 20'(32'sh691cdcbe); begin if (f %  16) begin w2[32:30] =  d>  (a <=  c) >  d[4:0]; w2 =  (k ===  g)
+  t5'(h[17:2]) ? {PU, a, w2}
      -  ~^ 16'd18442 :  d; end else begin w2 =  s3 <  c; w2 = 20'(f[1] >=  b	%  16); end end end end end endcase end
  always @(posedge clk) q2 <= w2;
  wire [19:0] w3 = ~& (h &&  k);
  assign q3 = a >>>  2 <<  (g[c] ? 32'sh707ff50f :  g[6:4]);
endmodule
