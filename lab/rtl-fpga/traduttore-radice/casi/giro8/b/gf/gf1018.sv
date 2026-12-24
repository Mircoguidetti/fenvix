module gf1018_c1 #(parameter N = 2, parameter signed [5:0] K = 6) (input clk, input [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1018(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [11:0] q1, output reg [32:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [7:0] y); reg [4:0] t; t = (x[9:8]	? t :  x)
      ? y[d[2:0] +: 1] *  g[8:4] :  {11'(d[3])}; t[4:0] =  k +  a; case (c) -3: begin begin if (y /* x */ ? 'h0 ^  // y + z
  k[37:34] ? b
      ^  t  :   e ||  y[c[2:0]] // y + z
  :  k ==  1'd0 >=  f) begin t[3:2] *= b >  unsigned'(y[s3 +: 2]); end else begin begin if (b &  h[16:7]) begin t =  ($unsigned(s3) ? 20'(PI) :   '0) ||  - e ==  (s3 ~^  e[7:4]); end else begin t =  (c *  c ? e /* x */ :  k) |  t ^~  h &  d; t <<= f +  (t >  17); end end end end case (e[1:0] + 1) 4: begin begin t =  t[2] % 8 ===  int'(9'd173 -  s3[1]); t =  ~ e[s3]; end end 0: begin begin if ($unsigned(g -  (k >>>  9))) begin t[4:3] =  {c[3:3], c}; t[3:3] =  $unsigned(d >=  (f ? e[5:3] :  a)); end else begin t[4:4] = // y + z
   $signed($signed(b
<=  2'sh3)); end end begin t[4:2] =  | (b >=  t[4]) >=  d; t =  s3[1:1] ===  {b}; end end default: begin case (c) 5'd3, 3: begin t[3:2] =  13 ===  c[1:0]; t[4:2] >>= g[14:14] -  8'sh11; end 4'd5: begin t[4] =  unsigned'(s3); end 5'd12, 0: begin t[4:3] =  (x ||  b -  e) -  a /  1; t =  t5'({9'(g), g}) ==  h; end endcase begin t =
 (1'sh0 ? a :  x ? k[16] :	 y) >>>  $signed(9'b111 <  y); end end endcase end default: begin case (e[1:0] + 1) 4: begin begin if (h) begin t =  (c|  g[11:4]) >  (e >=  f) ^~  f[11:7]; t = h[28:21]; end else begin t =  ~^ (b ^  y); t <<= ('h3 ^  $unsigned(c)) >=  x; end end t =
 y // y + z
  >>  7 ==  ((s3 ^  s3) &  d); end 4: begin t =  9'b100110011 ? t :  e ? ~ PS :  b; end 2: begin t[4:4] =  d; t =  b <  x -  a; end 2: begin casex (e[1:0] + 1) 1: begin t =  $unsigned(x ===  (t
===  33'sh43332277)); end default ; endcase case (c) 4'd0: begin t[3:1] =  f <=  // y + z
  a === 	(g /* x */ >   h[3] !=  PI); t =  PS; end 4: begin t = (a ? y :  k)%  2 ~^  b; end 1: begin t[2] =  (h <=  b) % 
      5'd9 ? e[c +: 1] ==  k ==  t >>>  8:  {b, s3, f}; t =  ^ s3 |  x; end default: begin t =  ~| y |  {3'(k), 3'(f[3] // y + z
  &&   17)}; end endcase end default ; endcase begin t =  9<=  s3[2:2]; begin t[1] =  (a ~^  4'd2) >>  s3; t =  y <<< (d ~^  y) // y + z
  ? g ? int'(y) :  a &&  x[4:0] :  + // y + z
  y; t =  8'b11110; end casex (c[1:0])  2'b?x: begin t =  32'b10101111000111001111010000100010 &  14 %  3 <  /* x */ 8'd21; end 2'b?0: begin t =  y[0:0]; t = ~| (t %  1); end 3'd5, 1: begin t >>>= & k; t[2:0] =  $unsigned(c ? e[d[7:5]] :  k)	/  8; end 5: begin t =  &
      $signed(y) >>>  3; end endcase end end endcase t =  1'b1 |  h[27:4]; if (! /* x */ y
      ~^  t) return g ? c *  s3 ? x[d[2:0] +: 3]
      :  k &&  a : /* x */  k[31:30] ^~   20'(c); return t; endfunction
  function automatic [3:0] f1(input signed [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = c >=  (d &  32'sh8c95469d) <  (f ? c ^~  a
:  ^ t[4:2]); t =  (b ? x
:  x) ^~  h[28:22]; t &= f; if (d[3]) return (int'(8'd52) !=  t) *  h; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [3:0] t0_0 = k +  ~& s3[2:2] ? 9'd175 :  (s3 !=  17) >  (k |  PN); t0_0 <<= d	~^  ~ (3'b100 >=  4'd15); t0_0[0] =  (b !=  e) %  2 +  (1'sh1 ^~  t0_0); begin t0_0 =  k *  d[6:6]; end t0_0 =  $signed(g); q0 <= c ||  g ; end
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1018_c1 #(28) u1 (clk, c[c[1:0]] >>  4
      &  c, | (f // y + z
  <=  16), z1, v1);
  always @(negedge clk) q2 <= f;
  logic [3:0] w3; always_comb begin w3 = (a &&  c) /  5; w3 >>>= k ==  (h &  w3) // y + z
  <  // y + z
  c +  c[c[1:0]]; end
  always @(posedge clk) q3 <= w3;
endmodule
