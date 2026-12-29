module s(input clk, input logic [0:0] x, y, output logic [3:0] n, output [0:0] v); wire z = x == y; wire [0:0] g = x ^ y; assign v = g; always @(negedge z) n = n + 1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_p0, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [0:0] o_v1);
  logic [0:0] r0;
  wire [0:0] p0 = (~(b ^ r0));
  wire  w0 = ^((a >> 1) + (p0 & r0));
  logic [3:0] n0;
  wire [3:0] n1; wire [0:0] v1; s u1(clk, (a == p0 ? a : p0), a, n1, v1);
  always @(w0) n0 <= n0 + a[0];
  always_ff @(negedge clk) r0 <= b;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
