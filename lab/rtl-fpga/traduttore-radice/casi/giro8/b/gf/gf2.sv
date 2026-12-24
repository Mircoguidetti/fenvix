module gf2_c2 #(parameter N = 5, parameter signed [5:0] K = 9) (input clk, input [3:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf2(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [12:0] q1, output [18:0] q2, output reg [31:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input signed [2:0] y); reg [15:0] t; t = s3; t <<<= b inside {9, [4:29]} ===  (c ? 32'b10001001110111100101011101110 :  y &&  t %  16); f0 = 9'(- x % 
      1); endfunction
  always @(negedge clk) q0 <= 33'sh1db821736
==  {PU} ^  (! // y + z
  f ^~  4'(4'sh6));
  byte r1 = 0;
  always @(posedge clk) begin begin if (^ // y + z
  (g <  (c[0] <<  7 >  b))) begin begin if (byte'(h ? {a, PU, e}
      :  s3)) begin r1 <=  c; end end casex ({a, b}) -3: begin begin if (b) begin r1[0] <=  g[14:1]; end end begin if (((b >=  g) %  (e ||  // y + z
  h) ===  (s3 ^~  f)) +  (h >=  ((h ^  k) <=  (a |  c)))) begin r1[4:4] <=  e; end end end 2'b?1: begin r1 <=  e[5:2] -  $signed(h) ? s3 ^~  ! c :  s3; r1[0] <=  f0(h ? b /* x */ >>  8 :  {k, PU, e[7:7]}, $signed(g[1] <<  3) // y + z
  -  (h[a +: 4] ? d :  g)); end 2'b?x: begin r1 <=  (8'd242 ^  s3 ^~  20'(8'sha0)) >>  5 >  'h6; begin if (^ (20'(c &&  k) &  ((a ||  /* x */ d) ~^  f[a +: 1]))) begin r1 <=  g[14:14]; end else begin r1 <=  (k !=  h ^  a) +  (f[3:2] /* x */ ^~  (d	||  f)); r1[c[1:0] +: 2] <=  ! 1'd1 >  g[c]; end end end default: begin begin if (e) begin r1 <=  (e[c +: 4] >>  /* x */ 0 ===  k) * 
      d; end end r1 <=
 d^~  $unsigned((a != h) +  & s3[2:2]); end endcase end end q1 <= r1 ^ d; end
  gf2_c2 #(.K(16'b1110100111011000)) u2 (.clk(clk), .x(16'd8624 <  PI), .y(- (!  f) ? PU // y + z
  /  a :  a), .v(q2[2:0]), .z(q2[18:3]));
  int unsigned w3; always_comb begin w3 = (s3[2:1] >>>  e<<<  4) +  ~& (! k); begin if (~ $unsigned(b)) begin begin if (^ (| r1 >>  4) ||  a	/  7) begin w3 <<<= f >>  1 // y + z
  ||  (a ^~  + s3) %  4; end end begin if (s3) begin w3 =  $signed(r1); begin if (2'd3 ? r1 :  r1 ^~  (k ||  c) ? '1 !=  r1 :  (1'sh1 ? w3 :
 h[25:13]) -  !e) begin w3[17:1] ^= a inside {4, [0:80]}; w3 =  f0(1 ? e :  r1 ? h[21:18] !=  s3	:  b >>  8, c); end else begin w3 &= c >>>  4; end end end else begin w3 *= c; w3 =  s3 ? r1[7:2] :  r1[3:2]; end end end else begin w3[31] >>= PN; end end w3[c[1:0] +: 2] >>>= ~&
      $unsigned(a) ~^  d; end
  always @(posedge clk) q3 <= w3;
  logic signed [30:0] r4;
  always @(posedge clk) begin r4 <=  {w3, 2'(~& a)}; q4 <= r4 ; end
endmodule
