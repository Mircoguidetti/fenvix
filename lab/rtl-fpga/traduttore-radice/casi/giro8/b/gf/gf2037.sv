module gf2037_c1 #(parameter N = 2, parameter signed [5:0] K = -3) (input clk, input signed [3:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2037(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [0:0] q0, output [35:0] q1, output reg signed [12:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [35:0] w0 = f <<<  9;
  assign q0 = k ? e +  b ==  k :  ! PN |  s3 ===  s3;
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf2037_c1 #(.K(1'd0)) u1 (.clk(clk), .x(9'd301 < 
(f ? a :  16'b1010000011111100)
      *  (1'b1 %  16)), .y({1{10'(h[28:28])}} - 	(c ? $unsigned(b)  :  a ? b :  g)), .v(v1), .z(z1));
  reg signed [31:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]] <= (c[0] >=  h[d[4:0]] &  b %  5'd9) !=  e[a +: 4] <<  4; q2 <= m2[s3] * d; end
  logic signed [31:0] w3; always @* begin w3 = e // y + z
  /  3; w3[28:18] =
 {2{PU}} ||  $signed(PN); begin if (d[4:3] >>  4  ? s3 <<<  9 :  h ? h : // y + z
   PU) begin casex (c[1:0]) 2'bx?: begin w3 += ! (w0 +  w3)  *  d[3]; end endcase begin if ((w0 || 	s3
? d :  PU) ? 15 :  e ? '0 << 	b :  s3) begin w3 =  $unsigned(s3)	/  5; end else begin begin if (20'(w0 *  ! 'h6)) begin w3 =  a + (c // y + z
  <<<  9); w3[16] |= (c ^~  h[30:19]) !=  'h4; end else begin w3[26:13] *= k[39:39] <  (s3[2:2] ? 1
:  s3) ? g ~^  /* x */ h ==  s3 :  (b ^~  f[d[2:0] +: 4]) <  (g[1] ^  w0); end end begin w3[27:26] =  ^ (e	/  4'sd5 <<<  (f >>  6)); w3[19:8] -= a; w3 *= (h -  (k[17:7] ? 12 :  a)) /  16; end end end end else begin begin w3[8:2] =  9'(a)	!=  a /* x */ ==  (! e[7:4]? 0 |  w3 :  9); w3 =  PS >=  d[d[7:5]]; end begin begin if ((signed'(g) &  4'sh5) <<<  a
/  5'd9) begin w3 =  f
      ? h[g[4:0]] : {f, s3} ? g[d[2:0] +: 2] :  h %  3'sd2; end else begin w3 =
       ~^ b; end end end end end end
  always @(posedge clk) q3 <= w3;
endmodule
