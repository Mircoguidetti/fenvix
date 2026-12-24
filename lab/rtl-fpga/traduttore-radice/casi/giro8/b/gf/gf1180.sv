module gf1180_c1 #(parameter N = 2, parameter signed [5:0] K = 14) (input clk, input signed [3:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf1180(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output [15:0] q1, output reg signed [32:0] q2, output [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [3:0] w0; always @(*) begin w0 = b; w0 =  + (c ||  - e[c[2:0]]); end
  always @(posedge clk) q0 <= w0;
  wire [7:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1180_c1 #(.N(11), .K(-4)) u1 (.clk(clk), .x(+ d[c +: 3] >>  t5'(d)), .y(|(a ==  a)), .v(v1), .z(z1));
  always @(posedge clk) begin : b2 automatic integer t2_0 = d ? g ===  d ~^   (s3[0] ? c  :  f) :  1'd0; automatic logic [0:0] t2_1 = $unsigned(e <  (s3 &   d)); begin if (5'd2 /  5  ? k | a : // y + z
   33'd8337491349) begin t2_1 =  (d[c +: 3] ? ~| f[6:6] :  t2_0 ^  k) ? k :  'h6c +  k[39:35] ||  s3 >  w0; end else begin case (d[7:5]) 3'd2: begin t2_1 =  h
      ~^  {8'(k <=  t2_1), c, k}; end -3: begin t2_0[c[1:0] +: 4] *= {b, s3, w0}; end default: begin t2_0 -= ~& (c ===  t2_0) <<<  3; end endcase t2_1 <<= $signed(~ e); end end t2_1 =  k; t2_1 >>= f +  e  >=  s3 |  c >> 	2; q2 <= - d[7:2] ; end
  wire signed [7:0] w3 = (g[12:11] &&  b ? f /* x */ ==  14 :  e	&  d[d[7:5]]) &  b >  20;
  assign q3 = 4'(k);
endmodule
