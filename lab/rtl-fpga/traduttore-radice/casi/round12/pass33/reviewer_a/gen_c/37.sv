module s(input clk, input logic [69:0] x = 70'd33, y, output logic [3:0] n, output [69:0] v); wire z = ^x; wire [69:0] g = x ^ y; assign v = g; always @(posedge z) n = n + 1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_r1, output [69:0] o_r2, output [69:0] o_p0, output [69:0] o_p1, output [69:0] o_p2, output [3:0] o_n0, output [69:0] o_v0);
  logic [69:0] r0 = 70'd4;
  logic [69:0] r1;
  logic [69:0] r2;
  wire [69:0] p0 = ((r1 ^ r1) & (a >> 1));
  wire [69:0] p1 = ((r2 == r0 ? r2 : r0) == (p0 >> 1) ? (r2 == r0 ? r2 : r0) : (p0 >> 1));
  wire [69:0] p2 = ((p0 + p0) >> 1);
  wire [3:0] n0; wire [69:0] v0; s u0(clk, r2, 70'd56, n0, v0);
  always_ff @(posedge clk) r1 <= r1 + 1;
  always_ff @(posedge clk) r2 <= r2 + 1;
  always_ff @(negedge clk) r0 <= a ^ r0;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
