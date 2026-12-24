module gf2066_c2 #(parameter N = 4, parameter signed [5:0] K = -20) (input clk, input [3:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf2066(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [0:0] q1, output [11:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = {PS, c, 12'(s3[1:1] &&  3)} <=  a; t =  (y !=  {g}) >>>  3; f0 = '0 <<<  k[12:3]; endfunction
  always @(posedge clk) begin : b0 automatic logic [0:0] t0_0 = (s3 ===  c) <=  5'd21 ? 9'(k[20]) |  d:  8; begin if ({g, a}) begin t0_0 =  | k[d[2:0] +: 4]; begin if (f[3] -  (14 &  s3[2:1]) ? | k :   h) begin t0_0 <<= {c, 8'(c[0]), a}; end else begin t0_0 =  {h[3], t0_0, PS}; t0_0 =  d; end end end else begin t0_0 =  + 5'd15; t0_0 =  b ||  c &&  a; end end t0_0 =  ~^ (f[8:3] >  a) >>>  0; q0 <= {4{c[3:1]}} ; end
  logic [2:0] r1;
  always @(posedge clk) begin r1 <=  s3[1:1] | (g[8:7] &  a) <<< 	4; q1 <= r1 + 1; end
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf2066_c2 u2 (.clk(clk), .x($signed((33'd237711919 ? h[10] :  e) // y + z
  ^~   h)), .y(g ||  r1), .v(v2), .z(z2));
  always @(posedge clk) begin : b3 automatic byte unsigned t3_0 = d %  3'sd2 ===  12 >>>  d; case (s3) -3: begin begin if ((~^ d >  t3_0 %  3'sd2) -  d) begin t3_0 >>>= ~ t3_0; casez (c[1:0]) 2'b10: begin t3_0[6:1] =  g; t3_0 =   ~  t3_0; end default: begin t3_0 =  a; t3_0[5:4] =  c >>>  9; end endcase end end end default: begin t3_0 >>= t3_0 > 	0 *  e[d[2:0] +: 3] /  4; end endcase t3_0 <<<= s3 <= 	int'(d); q3 <= ~ 'h9e57a96 ; end
endmodule
