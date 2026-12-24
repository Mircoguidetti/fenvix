module gf1054_c0 #(parameter N = 1, parameter signed [5:0] K = -13) (input clk, input [8:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y >>> 1;
endmodule
module gf1054(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [18:0] q0, output reg [0:0] q1, output reg [0:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [7:0] y); reg [4:0] t; t = unsigned'(t + f) ? {s3, PS, x} :  17; t[1] =
 y <=  d ~^  {PS}; t[3:3] =  f ? h[25:16] /  2 :  a // y + z
  >= 	c; begin if (e) begin t =  $signed(16); end else begin casex ({a, b}) default ; 1: begin t =  {k[32:24], e}; end 2'b?0: begin begin if (t5'('h7 <=  (y[6:3]
>  e))) begin t ^= $unsigned(t -  c); t[3:3] =  b ===  d; end end t[3:3] =  d ? t5'(h[21:18] <=  e):  8'd148 >  f !=  y; end endcase t = d &&  (y ? e :  32'd1646829951	==  x); end end if ($signed(t)) return int'(g[12:9]); return t; endfunction
  function automatic [7:0] f1(input [7:0] x, input [7:0] y); reg [15:0] t; t = x; begin casex (c) 5'd23, 2: begin t =  t >=  ! f; t[10] >>= signed'(d[5] %  7) ===  {PU, b, e}; end 4'b1?1?: begin t <<= $signed(c) ? (e[0] ? t // y + z
  : t) != $signed(t) // y + z
  :  t[8] +  (17 <<  s3); casez (s3) 3'b010: begin t =  $unsigned(k !=  b); t[12:0] =  f; end 3'b10?: begin t[14:11] >>>= b; end default: begin t >>>= t[d[2:0] +: 1]; end endcase end default ; endcase begin begin t[11] -= | (f ^  h) ||  c; t =  ~| $unsigned(c) != 
      d[0]; t *= t[12:10]
      ===   | c[2:1]; end end end begin if (~ (y[4] &&  c)) begin t[15] =  $signed((x // y + z
  ? g :  g) ||  f <=  g); t >>>= f >=  33'd3836589225 *  g[14:10] *  (14 >>  2); end else begin begin begin if (e[5:4]) begin t += (t |  s3) ^~  k[38:34] ? | k :  h -  s3 <=  33'sh815fade6; end else begin t =  6 <<  4; t =  (16'd13624 ~^  ~ 0) <<  5; end end t =  ~^ (+ (c !=  x)); casez (e[1:0] + 1) 1: begin t[d[1:0] +: 4] =  ~ (b ^~  g) &&  d /* x */ ^  y[7:4]; t =  $signed(d); end 2: begin t =  4'(g); end 3: begin t =  ~^ k; end default: begin t >>= (d[0] &  y) !=  e; t[9] += & signed'(c); end endcase end begin if ($signed(f)) begin begin t[8:6] =  e >=  c; t[7:3] =  $signed(t[3] <=  3'b1); end end else begin t &= ~  signed'(t +  /* x */ g[13:5]); end end end end f1 = (h ~^  // y + z
  19) >=  (a &  k ? ~
y :  t); endfunction
  wire [15:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1054_c0 #(22) u0 (.clk(clk), .x((h ^  b - 	b) /  7), .y($unsigned(5'sh1d
>  a ^  k[24])), .v(v0), .z(z0));
  always @(posedge clk) begin : b1 automatic logic signed [69:0] t1_0 = int'(g[d[3:0]] /* x */ -  18) +  c; t1_0 &= ! f
      +  ^ d; t1_0 =  4'(f); begin if (~
d ===  (e &&  g) ? 14 ^  (e ? d :  t1_0) :  f[c +: 1]) begin begin if (c
      |  f) begin casez (e[1:0] + 1)  0: begin t1_0 =  b; t1_0[43:22] =  h[d[4:0]] <=  ~^ s3 <<  6; end 4: begin t1_0 =   a; end 0: begin t1_0 &= 9'b0; t1_0[62:54] =  ~^ (2'd1 <  e ? ! h :  b ? h : s3); end 0: begin t1_0 =  ((f ? c :  a) &&  h[27:25]) >>>  {b, k}; end endcase begin if (~| s3
^~  9'sh167 +  e <<<  7) begin t1_0[54:37] -= $unsigned(b) |  (k ? k :  t1_0[d[2:0] +: 1] &&  33'sh8622543); t1_0 >>= g; end else begin t1_0 =  k < 	(g[14:2] >  (c ==  5'b10)); end end end end t1_0 =  $signed(s3) // y + z
  ||  {PU, e[4:2]} ~^   h; end else begin t1_0 &= + t1_0  >>  4 &  k; t1_0 =  ~| (t1_0[a +: 2] ? g :  s3) %  3; end end t1_0 =  9'(c <<<  9) *  a; q1 <= 'h76 >=  (k <<<  3 ===  e) ; end
  logic signed [30:0] r2 = 0;
  always @(posedge clk) begin casez (c[1:0]) default: begin r2[11:1] <=  g >=  c[2:1]; end 2'd0: begin case ({a, b}) -1: begin begin if (b) begin r2 <=  (f ^~  b) <=  (f1(d[3:3], e[a +: 2]) |  h); end else begin r2 <= /* x */  c; end end end 4: begin r2[29:6] <=  ~| ((3'b111 ? f :  33'b111010001011100110110010000111011) <<<  7); begin r2[c[1:0] +: 3] <=  d[d[7:5]]; r2[10:1] <=  h[c +: 2]; end end 2'd0: begin begin if ((9'b111 ==  a) <<<  0  ? {a, s3, c} ==  s3 *  5'sh4 :  & (c <<< 	2)) begin r2[28] <= /* x */  & ($unsigned(h) |  g[11:11]); r2 <=  {h, h[29:17]}; end else begin r2 <=  d ^~  b; r2 <= /* x */  + (g %  1); end end r2 <=  | ((s3 ? s3[2:2] :  h) <  e); end default ; endcase r2 <=  e; end 3'd1, 0: begin begin if (((k ? h[28:26] : // y + z
   k) // y + z
  ? s3[2:2] %  8
      :  c) <=  (c ~^  e *  k)) begin casez (e[1:0] + 1) default: begin r2 <=  a >>>  8 <=   ~ ('1? d[s3 +: 4]  :  b); r2[17:9] <=  (a |  PU) ^~  h ==   1'sh0; end 3: begin r2 <=   signed'(a ? $signed(k) :  s3[2:2]); end 0: begin r2[18] <=  h[g[4:0]] ^~  ('h52 ^  a)
      ? a // y + z
  :  $unsigned(g[6]); r2 <=  8'shfb ? b :  k ? k[36:13] :	 d; end endcase end else begin case (c[1:0]) 3: begin r2[17] <=  {b, 2'(b ? g :  c), b} >  32'd4245390478 >>  a; r2 <=  k	~^  (g ^~ k) <  c; end 3'd0, 1: begin r2[21:12] <=  (h  >>  (h ==  h)) +  + 16'shec7f; r2 <=  s3; end 4: begin r2[29] <=  & d; end 2'd3: begin r2 <=  - PN; end default: begin r2 <=  | k; r2 <=  $signed(g <=  f); end endcase begin r2 <=  (f ^  h[31:8]||  a) ===  h[d[4:0]] < e[6:5]; r2 <=  $unsigned(a); r2 <=  ((1 ? g :  e) ||  e[6] <  f[d[2:0] +: 4]) ^  d[3:3]; end end end end endcase q2 <= r2 ; end
  always @(negedge clk) q3 <= ~& (d
!=  s3);
endmodule
