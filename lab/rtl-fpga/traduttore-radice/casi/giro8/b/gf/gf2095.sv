module gf2095_c1 #(parameter N = 9, parameter signed [5:0] K = -7) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf2095(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output [23:0] q1, output reg [32:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = g[12:10]; t =  unsigned'(y >>  5); casez (e[1:0] + 1) 4: begin casex (c[1:0]) 2'bx0: begin begin if (8'b1010100	^~  (s3[0] ~^  g) ^~  s3) begin t =  4'({t, PS}); end else begin t &= ^ (c[c[1:0]] *  y[4:0]); t =  & d >>>  7; end end end 2'bxx: begin casex (c) 4: begin t &= b + 
e[4:2]; t =  g ^~  4 !=  a; end 5'd13, 1: begin t >>= x; end 4'bxxx1: begin t = // y + z
   ! g; end -3: begin t =  8'd64; end default: begin t[7:4] =
 c <<<  c; end endcase end default ; endcase end default ; endcase case (d[7:5]) 3'd7: begin begin if (g &&  h) begin case ({a, b}) 2'd2: begin t =  16'sh182b >>  1; t =  (e ? a :
       y) ~^  (s3  ? h &  k :  h >>>  9); end -2: begin t[c[1:0] +: 1] =  t5'(k); end endcase begin if (^ b |  c) begin t[4:2] =  {1'(y), y, PS} ^  d; t =  (~& b >>>  5) - 
      t; end end end end case ({a, b}) -2: begin begin t =  {4'(& d <=  f[9:3])}; t[8:8] <<= a; t[d[1:0] +: 3] <<= ~& (^ t); end t[8:0] =  & 5'sh16 % 
      16; end 0: begin t ^= h; t[3:1] =  {1{PU}}; end 3'd5, 3: begin case (c) 4'd12: begin t[c[1:0] +: 4] =  (g >>  (c ||  a)) /  5; t =  17 ~^  b ? a :  4'shb; end default: begin t =  &
      (x ? g :  4 ? g :  f); t += f <<<  (t[7:6] *  c ? 3'd4 %  3 :  t[s3 +: 3] &&  y[c +: 3]); end endcase end 5: begin case (e[1:0] + 1) 2: begin t =
       g <  a; t = a; end 2: begin t[5] =  (4 ||  k <=  PU) >  $signed(e); t <<<= x; end 3: begin t =  +  (e // y + z
  <<<  5); t =  (b ? 1 :  d[1:0] ? d :  h[12:5]) ^  g[d[3:0]] <<<  3; end 1: begin t = (16'shad23 >  f ||  e[6:6] &  h) ^~  f; end default: begin t -= e %  8 // y + z
  >  f >=  f[5:3] <<  {c}; end endcase end default: begin begin if (x ===  13 +  c) begin t[6:6] =  c >>  c &  d[1:0]; t *= ^ k; end else begin t =  a +  f[d[2:0] +: 4]; end end t[d[1:0] +: 2] =  {d, x[1]}; end endcase end 3'd7: begin begin if (c[3]) begin begin t[6:5] =  x; end end end begin case ({a, b}) 6: begin t &= e -  /* x */ c; t >>>= c; end 0: begin t <<<= y; end 7: begin t =  a; t =  a; end default ; endcase t =  t /  16 ? + y[0] :  y[7:4] >>>  6 ^~  t /* x */ >>  8; end end default: begin t[d[1:0] +: 3] =  {2{10'((g &&  y[7]) !=  a /* x */ >  k[d[2:0] +: 1])}}; end endcase f0 = PN; endfunction
  function automatic [9:0] f1(input [3:0] x, input [2:0] y); reg signed [8:0] t; t = $signed(y); casex (e[1:0] + 1) 2: begin t[7] =  20 &&  (h // y + z
  >  2'd2) >>>  /* x */ 7; end 4: begin begin if ((x ? e[6:0] <<  7 :  a) <  $unsigned(e <=  d)) begin t[5] =	 {a, b}; t += PI !=  - (x &  h); end end end default: begin case (d[7:5])  4'd7, 1: begin begin if (a ===  x) begin t[5] =  h; t[c[1:0] +: 1] =  1'd1 +  $signed(a  >  k); end else begin t[d[1:0] +: 2] =  f[4:0]; t[5:0] =  {b, t}; end end end 4'd4, 1: begin begin if (~ s3[1]) begin t =  $unsigned(y // y + z
  ~^  15) >>> 	y; end else begin t[8:8] >>>= s3 +  y %  7; t =  x +  (c[3:2] <<<  0) // y + z
  ? 14 ? {e} :  c :  ! t[s3 +: 1] <<<  0; end end end 3'd5: begin t =  c[c[1:0]] ===  h >=  k; begin if (e // y + z
  & 	(d &&  (t[c +: 1] ||  32'd3810520828))) begin t >>= $unsigned(x  ==  f ? s3  ^~ 
9'b111110110 :
 a <  x); end else begin t =  d ^~  h[30:30]; t =  $unsigned(a) <<  - x; end end end endcase t =  | h[31:28] <=  g /* x */ ? h ^~   t :  | h ==  g; end endcase begin t[0] =  13 *  g; begin if ($unsigned(a) >=  h) begin t <<<= a
      *  d %  16; begin if (e) begin t <<= c; end else begin t[2] =  & k ||  e[6:0]; end end end else begin t[c[1:0] +: 2] -= $signed(d[a +: 4]); end end t =  + d ~^  d >= t ^  (c |  a ^~  k[14:3]); end f1 = c; endfunction
  reg [0:0] r0 = 1;
  always @(posedge clk) begin begin if (2'sh0 !=  (s3[1:1] ^  19) ? 9'b10011100 :  a) begin case (d[7:5]) 5: begin r0 <=  s3; casex (d[7:5]) 4'd0, 1: begin r0 <=  b > 
      (c[c[1:0]] &&  a) >>>  0; end default: begin r0 <=  a /  2; r0 <=  d[d[7:5]]; end endcase end 1: begin begin if ({4{h}}) begin r0 <=  k +  (e  >>>  9'd105); r0 <=  c; end end end 3'd3: begin r0 <=  h[30:21] >  1'sh1
      >=  a /* x */ ? h[g[4:0]] > {h}
:  ~|b; begin if (c[c[1:0]] ^~  e[d[2:0] +: 1]) begin r0 <=  b; r0 <=  ({1'(e), 12'(a), g} &  g) *  s3; end end end 3'd6: begin begin if (b %  1) begin r0 <=  ^ k[25]; end end r0 <=  k  <<  k; end default: begin r0 <=  ~ (c
      ==  a) %  5; end endcase end end q0 <= r0 ; end
  wire [3:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf2095_c1 #(15) u1 (.clk(clk), .x(-	g[11:5] >>  3), .y(f ^~  9'(k ? a  : d)), .v(v1), .z(z1));
  logic signed [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 59; else casex (d[7:5]) default ; 3'b?0x: begin case (c) 4'd10: begin r2 <=
 9'b100110001; r2 <=  {8'(g[d[2:0] +: 3])} >>>  1; end default ; endcase begin if (~^ (+ b) !=  b) begin r2 <=  (c[2:2] &&  1'd1) <<  8; end end end 4'd3, 1: begin begin r2 <=  c ==  {e[0:0]}; r2 <=  r0	!=  r0 ==  ({g, r0} ^  (k |  g)); end end 3'b??x: begin begin if ({10'(a), PS, g} ? t5'(k[d[2:0] +: 1] >= 
      r0) :  g[6]) begin case (d[7:5]) -2: begin r2[37] <=  a ? s3 :  d ^ d[5:3]; r2 <=  f1(h[26:21] +  f, {a, PS}) ||  f; end 5: begin r2[31] <=
       & a  <  b <<<  a *  e; r2 <=  4'sh4>  // y + z
  (s3[2:2] <= 
f) <<< 
      9; end default: begin r2[65:58] <=  {PU, f, b} ? (r0 ||  4) >=  b %  8	:  c[1:1]; end endcase end else begin case (c) 4'd4: begin r2 <=  unsigned'((r0 <  // y + z
  c)  +  d[6:0]); end 4'd10: begin r2 <=
 e[a +: 4] ? g :  e; end 5: begin r2 <=  k / 
      5; end default: begin r2 <=  s3[0:0] ===  f; end endcase end end end 3'b00x: begin r2 <=
       9'(a) <  r0; r2 <=  {d, PS, PS} <=  k; end endcase
  always @(posedge clk) q2 <= r2;
  reg [7:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]] <= a ||  ! r2; q3 <= m3[s3] ; end
endmodule
