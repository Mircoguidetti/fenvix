module gf1109_c2 #(parameter N = 1, parameter signed [5:0] K = 6) (input clk, input [7:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1109(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [63:0] q1, output [23:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [7:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else r0 <=  ~ {f, PS};
  always @(posedge clk) q0 <= r0;
  logic signed [11:0] w1; always @* begin w1 = e[d[2:0] +: 2]  ? h :  s3; w1 *= {7'(f), k, e}; w1 =  (b << 	8) +  r0[5:1]; end
  always @(posedge clk) q1 <= w1;
  wire [3:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1109_c2 #(.K(33'd7010631405)) u2 (.clk(clk), .x((a >=  /* x */ (d[s3 +: 1] === 	s3)) <<< 
      (32'd304669829 ===  $unsigned(g))), .y(8'd192 <<<  w1 ||  w1), .v(v2), .z(z2));
  wire signed [19:0] w3 = ! // y + z
  (f <  /* x */ ('0 ==  w1));
  assign q3 = a &  h;
endmodule
