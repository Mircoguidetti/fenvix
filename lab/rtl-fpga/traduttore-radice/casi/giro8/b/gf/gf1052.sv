module gf1052(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [32:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = g %   3; t0_0 =  ~^ (s3[2]  -  (f -  2)); begin if ({PS, PU, h[28:26]} <  d
      <<<  1) begin begin begin t0_0[2:1] &= | (d ? g :  b) <  (c ? a  :  ~^ // y + z
  h); end end begin if ({3'(t0_0), s3} |  ~& (e[7:7] >=  t0_0)) begin begin t0_0[2:2] =  (k[39:38] &  (33'b110001100110100011010011111000000  |  t0_0[1])) >=  a /   16; end t0_0 =  e && 
a
      |  b ===  k[37:34]; end else begin casex (c) 4'b?1x1: begin t0_0 =  {c, e}; t0_0 =  ~^ a; end 4'b?x11: begin t0_0 =  $unsigned(f); end 5'd1, 1: begin t0_0 >>= h < t0_0 ^  k; t0_0 =  {e[6], PS}; end default ; endcase t0_0[2:2] =  ~^ (d ==  d[a +: 2])
      /  7; end end end else begin begin if ($signed(16'b1010001001001001 ~^  8'b1001111)) begin begin if ({PS, d[5:5], f}) begin t0_0 =  h; end end end else begin begin if (k >>>  0) begin t0_0 =  ~& b; t0_0 |= f; end end begin if (d[1:0] !=  c[c[1:0]] ~^  e[2:2]) begin t0_0 =  b %  8; end else begin t0_0 = a; end end end end end end t0_0[2:1] =  $signed(g[c +: 2]); begin if (s3 *  s3[1:1] >  ~& e) begin t0_0 =  (a ||  k) // y + z
  >>>  3 /* x */ ^ 	c; t0_0[2:2] <<<= k; end else begin t0_0 =  f[a +: 4]; end end q0 <= g <<  8
      <<< 
(20'(33'sh1e487c599) &  c[0:0]) ; end
  reg [69:0] r1;
  always @(posedge clk) begin r1[d[1:0] +: 3] <=  16'shd0f9; q1 <= r1 ; end
  always @(negedge clk) q2 <= b ===  g;
  bit [5:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 0; else begin if (d) begin r3 <=  $signed('0); r3[3] <=  a; end end
  always @(posedge clk) q3 <= r3;
endmodule
