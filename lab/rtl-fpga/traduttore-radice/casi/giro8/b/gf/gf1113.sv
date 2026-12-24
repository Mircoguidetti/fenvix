module gf1113_c3 #(parameter N = 5, parameter signed [5:0] K = 9) (input clk, input signed [8:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1113(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output [31:0] q1, output signed [3:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [7:0] y); reg signed [4:0] t; t = y ^~  ({a} ? e :  h); t =  ((f ? y :  b) ? k ^~  b :  | PI) ^~  c >>  ('h69f382f7 <  g); t =  x <<  (4'b1111 <=  t); if (^ e) return g; return t; endfunction
  function automatic [7:0] f1(input [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = (1'b0 >=  '0 ^~  t) %  5; case (e[1:0] + 1) 1: begin t =  c[3:3] -  | ('h59d174ed >>>  g[6]); t =  $unsigned(s3 <<<  3 ^~  f); end endcase begin begin if (b +  8'she1 ==  a) begin casez (s3) 6: begin t =  ~& x; end 3'b10?: begin t =  c ^~  ^ a; end 3'b?1?: begin t <<= 14 &  (5'sh11 |  c); t =  g[a +: 1] >=  s3; end default: begin t =  a; end endcase end end begin t =	 g[d[2:0] +: 4]; begin if (~ ((s3[2:2] ? t :  a) /* x */ >= 	g[c +: 2] /  7)) begin t[4:4] -= ^
(h <=  f) ==  ((d[7:5] ? e[s3] :  y[1:0]) ^  | 'h4e848713); t =  k <=  s3 !=  d[7:7] ~^  // y + z
  (e != 	a) >=  c; end end end t -= (k ? g[11:11] <<  2	:  k)  <  f; end if (5'd3 %  8 >>>  9) return {d[6:6]}; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [31:0] t0_0 = d; t0_0 =  f[a +: 3] ? a >>  5 :  a; begin if ({8'(t0_0 ~^  g[15:15] ||   h >>  6), s3[0], e[s3 +: 2]}) begin begin if ($unsigned(f)) begin t0_0 =
       {f}; end else begin t0_0 =  ~^
d[4:4]; end end casex (e[1:0] + 1) default: begin t0_0[29:29] =  h[d[4:0]]; end 0: begin begin if (t5'(signed'(f)) /* x */ ^ 
      h[g[4:0]]) begin t0_0 =  {4{k}}; end else begin t0_0 =  (a &&  (2'sh3 ? d :  PS)) +  (e ~^  7); t0_0[20:2] ^= e /  8; end end begin if (c[0:0] %  2 && 
f) begin t0_0 =  b ==  h	^~ 
(k ===  g[2:1]) <<  9; t0_0 =  {c}; end else begin t0_0 ^= a; t0_0 =  h <  k	<=  (f ~^  a) ? {3{c}} ===  b *  18 :  (k	? c[3:3] :  2'sh0) &&  g; end end end 4: begin t0_0[d[1:0] +: 2] *= ~ t0_0[17:7] <<  {PU} ||  (e ? '0 :  19); t0_0 = /* x */  t5'(4'd2 ? a >>  f :	 d); end endcase end else begin t0_0[d[1:0] +: 1] = // y + z
   g[14:11]&  (k ~^  d) >=  PU + 
s3[1:1]; t0_0 =  + ((e <=  1'd1)	>>  7); end end q0 <= e ; end
  wire signed [19:0] w1 = (a ? k :  f[s3 +: 1]) &&  f0('0 /* x */ ^~  h, a // y + z
  ||  a);
  assign q1 = k[39:39] >>  2;
  wire [19:0] w2 = ~| (~| (k // y + z
  -  3'sh4));
  assign q2 = b	|  c;
  wire [15:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf1113_c3 u3 (.clk(clk), .x(1'd0 &  9 ? unsigned'(h) :  a  ? 19 :  {g}), .y(~ (c <<  d ? w1[19:15] :  {1'(a), 3'(19)})), .v(v3), .z(z3));
endmodule
