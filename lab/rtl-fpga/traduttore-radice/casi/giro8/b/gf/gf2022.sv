module gf2022_c1 #(parameter N = 9, parameter signed [5:0] K = -12) (input clk, input signed [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = x % 5;
endmodule
module gf2022(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [11:0] q1, output reg [0:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [7:0] y); reg [15:0] t; t = byte'(byte'(g[c] >  d[c[2:0]])); casex ({a, b}) -1: begin t =  g[5] <  k ^  d ^~  2 *  x <<  8; t[12] =  $signed(h) !=  7 |  d	<=  a; end 2'b00: begin t =  f[9:6] %  3'sd2 ? & PI :  & c[2:2]; begin if (s3 <<  (c >>  /* x */ f[9:6])) begin begin t =  h; end t =  ((b ? 7 :  x[2]) >=  s3) %  5; end else begin t =  k || 
b <= 	b; t ^= ~| (! (h[15:7]  !=  k[d[2:0] +: 2])); end end end 2'b?0: begin begin if (~& (c ===  (5'd1	^  x))) begin t <<<= ! b; begin t =  ($unsigned(e) >=  $unsigned(e[4:0])) %  /* x */ 1; t[13:13] =  1'd0; t =  t >  (+ c /* x */ ==  c[1:1] *  b); end end else begin t[12] =  k /* x */ /  1; end end end default ; endcase casex (c) 4'bx?0x: begin t =  x <<  2
      <<<  x ? f <<<  5 :  k /  4'sd5 &&  ~| k; end 4'b??x?: begin t =  s3 >  c; end -2: begin t =  (k /* x */ <<<  /* x */ | c) -  ((c ? x[2:1] // y + z
  :  d) !=  {d, t}); case (s3) 3'd6: begin t[14:14] &= (c ? b >>>  7 :  t) >  ('h425ae5e &&  c); t[12] =  {s3} ~^  h &  f; end default: begin t[3] =  e; end endcase end default ; endcase if (g /* x */ +  'h321071db <<  6 <<<  9) return (e ===  b) // y + z
  *  // y + z
  (h +  unsigned'(g)); return t; endfunction
  always @(posedge clk) begin : b0 automatic t5 t0_0 = {e} ==  (d[7:7] ==  6 !=  c); automatic logic [69:0] t0_1 = {4{e}}; begin if ((4'b1 >=  g) *  f[11:9]) begin t0_1 >>>= 8'd83*  (& a >>> 	s3); t0_1 =  {PS, g, PS}; end else begin casex (s3) default: begin t0_1[35:0] =  a >>  d < 
g[15:12] ^~  // y + z
  $signed(h); end 3'bx0x: begin t0_1[c[1:0] +: 4] =  $signed({k}); t0_0 =  ^ (|
      b) &&  a ===  h; end 3'b00?: begin t0_0[0:0] =  ! 19; t0_0[4:2] &= (f ||  g[12:0]) // y + z
  |  (16'd34057 |  (a ? t0_0 : // y + z
   15)); end endcase end end begin if (h[17:13] ? t0_0 * 
(9'b110100111 +  h) :  c) begin t0_1[51] =  | {1{t0_0[3]}}; end end t0_0[4:1] =  e; t0_1 =  $signed(f) >>  t0_0; q0 <= ~ ((t0_1 ? h :  a) <<   7) ; end
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf2022_c1 u1 (clk, f0(8'shac, h) >=   '0, ~^ c ==  f0(d[3], d) >=  32'sh8d29d042, z1, v1);
  always @(negedge clk) q2 <= ~ c;
  logic [0:0] w3; always @* begin w3 = a ||  c
<<  0; begin w3 =  &	4'(12 %  3'sd2); case ({a, b}) 3'd2, 1: begin begin if (~9'sh33 >  (k <  // y + z
  (d[d[2:0] +: 2] ==  h[28:20]))) begin w3 =  $unsigned(& h); end else begin w3 += e ~^  + (s3 *  s3); end end begin if (w3 %  4'sd5 <<<  a >=  (d /* x */ ~^  e)) begin w3 =  w3 ===  h !=  ((g ? g[c +: 1] :  a) ? c :  ~^ 4'd8); w3 >>= ^ d ? b <=  (g | 
a)
      :  (h ~^  k) *  w3; end end end 2'd0: begin casex (e[1:0] + 1)  2: begin w3 |= $signed(e) <<<  3; end 4: begin w3 =  a >>>  9; w3 =  (k	? k <<<  // y + z
  3	:  g) *  {PS, PS, b}; end 4: begin w3 =  a; w3 =  g
==  (+ PS ? e  :  k[27:3] |  w3); end endcase end default: begin w3 =  4'(PN	>>  w3) <  +
      (b * 
1'sh0); end endcase end end
  always @(posedge clk) q3 <= w3;
endmodule
