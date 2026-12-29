module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = ^x; wire [0:0] g = x ^ y; assign v = g; always @(posedge z) n = n + 1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_r1, output [0:0] o_r2, output [0:0] o_p0, output [0:0] o_p1, output [3:0] o_n0, output [0:0] o_v0, output [3:0] o_n1, output [0:0] o_w1, output [3:0] o_n2, output [0:0] o_v2);
  logic [0:0] r0;
  logic [0:0] r1;
  logic [0:0] r2;
  wire [0:0] p0 = (r2 | b);
  wire [0:0] p1 = ((b + r0) == (r2 == b ? r2 : b) ? (b + r0) : (r2 == b ? r2 : b));
  wire [3:0] n0; wire [0:0] v0; s u0(clk, 1'd0, r0, n0, v0);
  wire  w1 = ^(r1 == a ? r1 : a);
  logic [3:0] n1;
  wire [3:0] n2; wire [0:0] v2; s u2(clk, a, r0, n2, v2);
  always_ff @(negedge clk) r1 <= a;
  always_ff @(posedge clk) r2 <= a ^ r2;
  always @(negedge w1) n1 = n1 + 1;
  always_ff @(negedge clk) r0 <= a ^ r0;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_w1 = w1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
