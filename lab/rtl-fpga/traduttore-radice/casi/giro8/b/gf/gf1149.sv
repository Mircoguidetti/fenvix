module gf1149_c1 #(parameter N = 2, parameter signed [5:0] K = -6) (input clk, input signed [7:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf1149(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output [15:0] q1, output reg [12:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [47:0] r0 = 0;
  always @(posedge clk) begin case (d[7:5]) -1: begin begin if (c) begin r0 <=  $signed(5'b11110 ? f >  k[a +: 2] : b); end else begin r0 <=  $unsigned({c[c[1:0]], b}); end end end 3'd7: begin r0 <= /* x */  (f <=  h[g[4:0]]) <<<  4 &  e; r0 <=	 g *  2
      &&  // y + z
  f[10:7]; end -1: begin r0[d[1:0] +: 2] <=  h[25:8] // y + z
  <=  s3 >>  8; end endcase q0 <= r0 + 1; end
  wire [7:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1149_c1 #(.N(11), .K(-9)) u1 (.clk(clk), .x(s3 &&  // y + z
  b), .y(s3), .v(v1), .z(z1));
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin if ((h[c +: 2] !=  b) >>  ({h[8:2], g} ===  f)) m2[d[2:0]] <= {d[0], k}  >>>   int'(d); q2 <= m2[c[2:0]] + e; end
  t5 r3;
  always @(posedge clk) begin begin if (f <<  7) begin r3[4:3] <=  h[g[4:0]] *  ('h2a !=  (g ? d : h)); r3 <=   e &  /* x */ b ? k :  $unsigned(g)
^  e ==  // y + z
  g; end end q3 <= r3 ; end
endmodule
