module gf1071_c2 #(parameter N = 6, parameter signed [5:0] K = -9) (input clk, input signed [32:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf1071(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [0:0] q1, output [15:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = y[1:0]; begin t[6:6] >>= d // y + z
  <<<  6; case (e[1:0] + 1) 0: begin t = d; end 3: begin t =  ! (h >>>  4); begin t[11] &= b &&  20; t =  x; end end 3: begin t <<<= b; end 2: begin t =  x %  4'sd5; end default: begin t[d[1:0] +: 4] -= (a ? g / 4'sd5 :  g) !=  // y + z
  c[2:2]; end endcase t =  {e, PU, d}; end f0 = g[15:15]; endfunction
  function automatic signed [7:0] f1(input [10:0] x, input signed [2:0] y); reg [15:0] t; t = e >  g[12] // y + z
  >>  4; t &= 5'b110 &  16'd51788 ? a
      >>  0 :  (s3[2:1] &&  1'sh0) |  a ^~  d; t[12] <<= 16'b1100100001101000 +  (15 <<<  k); f1 = (33'd3750928644 >>  (15 || 	33'sh1a2b1ffae)) +  /* x */ (20'(c)
|  (g[a +: 1] ? y :  e[4])); endfunction
  reg [30:0] w0; always_comb begin w0 = $unsigned(h) |  f; w0[21:9] = // y + z
   $signed($signed(s3[2:2])); end
  always @(posedge clk) q0 <= w0;
  reg [6:0] r1;
  always @(posedge clk) begin r1[5:2] <=  $unsigned(a) <<  PU &&  'h6; q1 <= r1 + 1; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1071_c2 #(.K('hcc)) u2 (.clk(clk), .x(('h7 <<<  7 &  ! PU) ==  w0[a +: 3]), .y(b ^  e[6:6]), .v(v2), .z(z2));
  wire [2:0] w3 = h /  4'sd5;
  assign q3 = k[34:19] *  // y + z
  (2'sh2 ~^  e);
endmodule
