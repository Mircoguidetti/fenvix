module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = x < y; wire [0:0] g = x ^ y; assign v = g; always @(negedge z) n = n + 1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_p0, output [0:0] o_p1, output [3:0] o_n0, output [0:0] o_v0, output [3:0] o_n1, output [0:0] o_w1, output [3:0] o_n2, output [0:0] o_w2);
  logic [0:0] r0 = 1'd0;
  wire [0:0] p0 = ((r0 + a) >> 1);
  wire [0:0] p1 = (p0 == (r0 + a) ? p0 : (r0 + a));
  wire [3:0] n0; wire [0:0] v0; s u0(clk, (r0 ^ b), 1'd0, n0, v0);
  wire  w1 = p0;
  logic [3:0] n1 = 4'd3;
  wire  w2 = ^((r0 | b) >> 1);
  logic [3:0] n2 = 4'd3;
  always @(w2) n2 <= n2 + r0[0] + 2;
  always_ff @(negedge clk) r0 <= a ^ r0;
  always @(negedge w1) n1 = n1 + r0[0] + 2;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_w1 = w1;
  assign o_n2 = n2;
  assign o_w2 = w2;
endmodule
