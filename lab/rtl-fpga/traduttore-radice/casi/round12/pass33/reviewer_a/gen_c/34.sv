module s(input clk, input logic [32:0] x, y, output logic [3:0] n, output [32:0] v); wire z = x < y; wire [32:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [32:0] a, b, output [32:0] o_r0, output [32:0] o_r1, output [32:0] o_p0, output [32:0] o_p1, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [32:0] o_v1, output [3:0] o_n2, output [32:0] o_v2);
  logic [32:0] r0;
  logic [32:0] r1;
  wire [32:0] p0 = ((r0 & r0) == (b | a) ? (r0 & r0) : (b | a));
  wire [32:0] p1 = ((p0 ^ a) == (p0 + a) ? (p0 ^ a) : (p0 + a));
  wire  w0 = ^(b >> 1);
  logic [3:0] n0 = 4'd3;
  wire [3:0] n1; wire [32:0] v1; s u1(clk, (r0 & r1), r1, n1, v1);
  wire [3:0] n2; wire [32:0] v2; s u2(clk, (~r0), 33'd45, n2, v2);
  always_ff @(posedge clk) r1 <= a;
  always @(posedge w0) n0 <= n0 + 1;
  always_ff @(posedge clk) r0 <= a;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
