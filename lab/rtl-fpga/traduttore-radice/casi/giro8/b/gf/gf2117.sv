module gf2117(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [0:0] q0, output reg signed [0:0] q1, output reg [7:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = (t &  f[1]) >>  4; begin if (x) begin t = f ^  5'sh9 &&  {3{h}}
& 	a; end else begin begin if (h >>  g  ==  e[5:3]) begin t >>= t <<<  b /* x */ <<<  8; end else begin t =  e[c[2:0]]; begin if ((b ==  g ? d &  e
      :   f[11:6]) -  (1'b0 ? k /* x */ &&  e  :  a)) begin t =  t >>  3; t =  ((h ? h[30:30]:  c) |  t) %  8; end end end end end end t ^= {2{12'(x ===  e)}}; t[6:4] =  $unsigned(t5'(d[c +: 4])) ? k % 
2 :  g >=  e ? {t, k} :	 {2{a}}; if ($unsigned(a) <<  4) return h >>>  ((b ? 11 :  k[d[2:0] +: 2]) ===  int'(f[c +: 2])); return t; endfunction
  function automatic signed [3:0] f1(input signed [7:0] x, input signed [7:0] y); reg signed [4:0] t; t = b >>  // y + z
  6; t =
       y[5:5] <  (d	|  a)	===  (3'd7 &  y); if (t) return $signed(t); return t; endfunction
  wire signed [7:0] w0 = {3{PS}} ==  ~& 8'd231 -  e;
  assign q0 = & (h %  5'd9);
  always @(negedge clk) q1 <= (b ? a <  k :  k) ? (a
? 3'sh2
:  g) /* x */ *  8'b1010100 :  ~| PS &&  s3;
  always @(negedge clk) q2 <= 32'd3346380800 <  s3 <=  a;
  reg [7:0] m3 [0:7]; always @(posedge clk) begin m3[s3][3:0] <= s3 <=  unsigned'(a); q3 <= m3[c[2:0]] * d; end
endmodule
