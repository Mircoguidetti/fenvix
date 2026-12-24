module gf1030_c3 #(parameter N = 8, parameter signed [5:0] K = 18) (input clk, input [3:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf1030(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [3:0] q1, output reg [3:0] q2, output [10:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = k >> (f
      <<<  h) &  // y + z
  g; t =  e; t[5:4] =  x < 
      (5'd18 <=  a <<  3); f0 = | $unsigned(8'sh6b) ? b >=  (d[6:4] ^~  c[c[1:0]]) :  5'd27 -  f; endfunction
  function automatic signed [7:0] f1(input signed [3:0] x, input signed [7:0] y); reg [4:0] t; t = s3; begin if (s3 ^  7 >=  k) begin begin if (e[0]) begin begin if (y[2:0]
      ^~  - s3) begin t -= | d; end else begin t =  f ? a :  'h2384364; end end t =  4'(c) <=  // y + z
  5'b11111; end else begin t[3:2] <<= byte'(a &  c) <=  t; case (s3) -1: begin t[4:2] =  b; t *= h	<=  f[s3 +: 2] ==  f; end 4'd0, 1: begin t[4:2] =  b /  5'd9	<  (h >=  // y + z
  $unsigned(b)); t[4:4] += | (4'd2 <  4'b1000 >= 	{2{f}}); end endcase end end t =	 h[21:15] ? g :  a; end end begin if (f[10:6]>  PU) begin t[4:4] =  signed'(& (s3
      -  k)); t >>>= g << 
9; end else begin t =  (- b ? a ===  f[a +: 2] :  b) &  // y + z
  {f[12:7], PU, g[7:5]}; case (c) 5'd22, 1: begin begin if (9'sh2c /  8) begin t =  x[3:0] >>> 
3 ? f[9] ? g /  7 :  e[d[2:0] +: 1] :  g +  | 32'shc31a9aa2; end end begin if (! (+ x)) begin t =  9; t = /* x */  a &&  y[s3] -  (g ^  x); end end end 5'd18, 1: begin begin if (+ {PS, s3, 9'(! e)}) begin t[4:4] *= t  <<  // y + z
  | (b ? a :  a); t[3:3] =  ! (|	t) /  1; end else begin t[4:2] <<<= byte'(f) ? 3'sh5 : /* x */  g ~^  y <<<  7; t[4] =  $unsigned(k[26:3]); end end end 5'd20, 2: begin t += {k, t}; end default: begin case ({a, b}) 4: begin t[3] &= b *  (| t <=  h[a +: 4]); end -3: begin t >>>= s3[2:1]; end 7: begin t[3] ^= (t[4:3] ||   ~ e) ^  y !=  /* x */ s3; t[3:3] =  x &  {e[s3], s3, c[3:1]}; end default: begin t[4:4] =  c[2:0] -  (b ~^ k); t =  $signed(k[6]) == 
(y && g); end endcase t =   ^ h; end endcase end end f1 = g[7] ^~  '0
      ~^  (c[1:1] ? t :  b) ? f[a +: 4]  ~^  20 ~^  c	:  (a ~^  y) <<<  7; endfunction
  logic [32:0] r0;
  always @(posedge clk) begin r0[27:23] <=   2 |  ~| $signed(a); q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [2:0] t1_0 = {k, b} %  5; automatic bit signed [9:0] t1_1 = (k >  r0[9:5])
      -  b /* x */ >=  (15 ^~  (r0 ? b :  f)); automatic logic [2:0] t1_2 = f >>>  0; begin if (^
a ? a // y + z
  ? 3'sh5 ? h :  t1_1 :  - 16'b111011001111101 :  f <  k ~^  s3) begin t1_1[8:7] =  a; end else begin begin if (h ||  f0(t1_0[2:2], c) >  (t1_0[1] ? b :  k)) begin t1_2 &= ~| t1_0; end end end end t1_0[1:1] =  ~& ((3 &&  7) ^~  (t1_2 |  4'b11)); q1 <= h[29:26]
/  5 ; end
  logic signed [31:0] r2;
  always @(posedge clk) begin r2 <=  b &  c &  a; q2 <= r2 ; end
  wire [7:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf1030_c3 u3 (.clk(clk), .x(+ (c[3:1] <<  9
!=   e  +  r2[a +: 2])), .y(h[24:6] +  (k <<< 	0) ? s3 :  k ~^  h), .v(v3), .z(z3));
endmodule
