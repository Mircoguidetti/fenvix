module gf2054_c3 #(parameter N = 2, parameter signed [5:0] K = 16) (input clk, input signed [8:0] x, input [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = y - x;
endmodule
module gf2054(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [32:0] q1, output reg signed [7:0] q2, output [18:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input [7:0] y); reg [15:0] t; t = x[3:3]; t =  h &  f[a +: 4] +  (t[15:4] ? x :  b); t =
       y >=  (s3 >  g ||  b); t[c[1:0] +: 3] =  c; f0 = $signed(h >=  y); endfunction
  function automatic [7:0] f1(input signed [10:0] x, input [7:0] y); reg signed [4:0] t; t = (h[g[4:0]] &  a) *  /* x */ (f >>  4); t =  s3; t[2:2] =  y; begin if (PI !=  h[d[4:0]] ? x  :
       s3) begin t[2] =  d; t =  d; end else begin begin if ({e[a +: 1], 2'(k[25:10] <  5'b1011), 4'((x <  h) <<<  0)}) begin casex (s3) 3'b11x: begin t =  h  *  (s3 -  d) ^~  (e <=  b) /  5'd9; t =
       ! ((c[1:1] ~^  f) ===  13); end endcase t[4:4] <<<= (s3
<=  12 ? t >>>  a /* x */ :  d ? c :  '0)
- 	h; end else begin t[4:4] =  t5'(g[7] |  x[a +: 3]) |  x >>>  1; end end t =  $unsigned(+
y[s3 +: 2] ? x :  y <  /* x */ k); end end f1 = y[7:7] >=  h !=  b
^~  e; endfunction
  always @(negedge clk) q0 <= a >>>  8;
  always @(posedge clk) begin : b1 automatic logic [30:0] t1_0 = d <=  a; case (c) -1: begin t1_0[17:5] >>= (t1_0 >>>  6 &&  ~&  b) ^  a; end default: begin begin if ($unsigned(1'sh0 <= 
      33'sh14d1179d3)) begin begin if ({1{9'(d)}} ~^  (s3 &&  g
      >  k)) begin t1_0 =  f0(h, c <=  e[3:2] %  3'sd2); t1_0 =  $signed(b ^~  b) >  e; end else begin t1_0 =  (2'sh2 |  20) ==  a	+  ~& a; end end end end t1_0 =  8'sh74; end endcase begin if (! (k ===  d[c[2:0]])) begin t1_0[6:4] <<= ^(c[c[1:0]] >  d); end else begin t1_0[13:3] |= a	^~  b ||  (d ~^   b) >=  h; end end casez (d[7:5]) 3'b?10: begin begin if ((s3 <<<  2 &  k) !=  (g /* x */ ? g :   32'd174476162)) begin t1_0 =   e %  16; end else begin t1_0[11] =   $unsigned(2) !=  (k[15] >>>  d[7:2] !=   c); end end begin if (- (k - 
      t1_0)) begin t1_0 = // y + z
   e >>  2; casez (c[1:0]) 2'd1: begin t1_0[21:16] =  (c |  t1_0) >=  (h ^  5'd21); t1_0 =  $signed(a) ^~  (e && 
      h) >  b; end default ; endcase end end end default: begin t1_0[9:6] =  {e}; t1_0 =  ($unsigned(k) >>  3) *  {h}; end endcase begin if (t5'(PN)
      |   (1'b1 ? s3 :   2 <=  f)) begin t1_0[22:15] =  (d ? b :	 f1(h, g)) ? e :  h; end else begin t1_0 *= (f ? t1_0 :  c) ? (h[29] !=  8'd79) <<  0 :  f; end end q1 <= a ; end
  always @(posedge clk) begin : b2 automatic logic signed [31:0] t2_0 = s3; automatic logic [11:0] t2_1 = g ? s3[1] :  d ||  h; automatic logic [32:0] t2_2 = int'(a); t2_2 =  'hf6 ^  f[12:10] ||  b &  e[c[2:0]] ~^  f; t2_0 >>= {t2_2, f, d}>=  f; t2_1[11] += b; q2 <= s3 ; end
  wire [15:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf2054_c3 u3 (.clk(clk), .x(g ^  {2{e}}), .y({b, e, PS}), .v(v3), .z(z3));
endmodule
