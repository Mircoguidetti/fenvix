module gf1034_c3 #(parameter N = 4, parameter signed [5:0] K = -18) (input clk, input [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf1034(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [3:0] q1, output reg [31:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg signed [8:0] t; t = 4'(c+  (h[22:20]
      >=  b)); begin if (($signed(k) ? g // y + z
  :  4'shb) |  $signed(k)) begin t[d[1:0] +: 1] ^= d; begin if (a) begin t[6:0] =  (a >  d[s3 +: 2]) *  ((3'b101 // y + z
  ? 1'd1 :  e) /* x */ / 5'd9); end else begin t[d[1:0] +: 1] =  c *  d[3:0] ===  (d ^~  f) ~^ 
      b; t =  x; end end end end begin if ('1) begin begin if (x) begin begin if ($unsigned(d[7:7]
      >=   f)) begin t[5] =  ~ g; t[5:2] =  8 !=  ((x
? y[2:0] :   'h17) &&  (g &&  k)); end else begin t <<<= y ^~ e // y + z
  ? f <=  32'd197046127 ? x[s3 +: 2] :  h :   a; end end begin if (k) begin t = {b, e}; end end end else begin t[8:8] =  d << 
      (g[d[3:0]] ===  b && 	{s3}); casex ({a, b}) default: begin t[7:7] *= {b, x, d}; t[5] =  (^ d[a +: 1] ~^   y) <=  $signed(b ? y :  a); end 4: begin t =  s3 >  x <=  h[28:26]; end 2'b1x: begin t[6:1] =  (s3 ^~ 
t[8:7]	~^  f) &  {c, g, f}; t =  t *  | int'(k); end endcase end end t[5:1] =  $unsigned(| (b >=  10)); end else begin t =  10
>  | (b
===  x); begin if (~|	(t[s3 +: 3] ||  t &&  e)) begin t[7:7] =  $unsigned(t) ==  (x[3:3] ? e >  t :
       2'sh0 >>  h); t[d[1:0] +: 3] += (c[2] ? x ? d[6:1] :  e :  9'(h)) <<  3; end end end end t =  'haa; if (s3[0] <<  6) return $unsigned(- y[2:2]); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [69:0] t0_0 = (a? a :  g) ===  ^ k; automatic logic signed [0:0] t0_1 = (s3[2] /  3'sd2 ===  h[d[4:0]])>>>  (12 >>>  7) *  (d[c +: 2] !=  d); begin t0_1 =  | // y + z
  (t0_1	? e :  f) <  (k[39:39] !=  c >  c); begin if (g ==  (g[12:3] ||  h)) begin case (e[1:0] + 1) 1: begin t0_1 =  $unsigned(f) >>>  0 ? c ===  f ? 4'd14 // y + z
  : /* x */  a +  d[c +: 4] :  t0_1 &&  d ? e ^  /* x */ k :  h; end default ; endcase end else begin t0_1 |= ~| (- k[27:22]) >>  // y + z
  3; end end t0_1 =  d %  2; end t0_0[66:4] =  $unsigned(k) !=  b; begin if ((s3
      >=  c) >>>  g) begin t0_0 =  (g ||  a) /  7 /* x */ &&  t0_1 >>> 
5; end else begin t0_1 =  (s3 // y + z
  &&  ^ s3) /* x */ |  a; end end q0 <= | (t0_1? '0 :  a) /  3'sd2 ; end
  always @(negedge clk) q1 <= f
^~ 
      g;
  always @(posedge clk) begin : b2 automatic logic [30:0] t2_0 = 16'd14545 ? c |  // y + z
  4'sh4 ? f	:  ~& a :   g[14:14] &&  k ===  b; automatic integer t2_1 = 4'(4'(c[2:0])); automatic logic [31:0] t2_2 = + {s3, 5'(h	<=  b), g}; t2_1[d[1:0] +: 3] =  {2{7'(g[9] >>>  2)}} ^~  g; begin if (s3) begin t2_1[11] =	 c[2] <=  s3[2:2] ~^  ~^ k
+  f; end end begin if (k ||  b) begin t2_0[13] += ~& /* x */ (int'(d[5:3]) *  f); end end begin t2_2 <<= 33'd4235567926	/  1 %  7; t2_0[12:7] >>= f; end q2 <= -k <=  g % 3 ; end
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1034_c3 #(.N(10), .K(-5)) u3 (clk, {4{9'(s3 >>  4)}} /  3, a, z3, v3);
endmodule
