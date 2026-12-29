module s(input clk, input logic [69:0] x = 70'd19, y, output logic [3:0] n, output [69:0] v); wire z = x != 0; wire [69:0] g = x ^ y; assign v = g; always @(posedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_r1, output [69:0] o_p0, output [69:0] o_p1, output [69:0] o_p2, output [3:0] o_n0, output [69:0] o_v0);
  logic [69:0] r0;
  logic [69:0] r1;
  wire [69:0] p0 = (a >> 1);
  wire [69:0] p1 = ((r0 == b ? r0 : b) ^ (p0 ^ a));
  wire [69:0] p2 = ((r0 ^ b) + (b >> 1));
  wire [3:0] n0; wire [69:0] v0; s u0(clk, 70'd63, p0, n0, v0);
  always_ff @(negedge clk) r0 <= b;
  always_ff @(posedge clk) r1 <= a ^ r1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
