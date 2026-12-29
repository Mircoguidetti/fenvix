module s(input clk, input logic [3:0] x = 4'd10, y, output logic [3:0] n, output [3:0] v); wire z = ^x; wire [3:0] g = x ^ y; assign v = g; always @(posedge z) n = n + 1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_r1, output [3:0] o_p0, output [3:0] o_n0, output [3:0] o_v0, output [3:0] o_n1, output [3:0] o_v1, output [3:0] o_n2, output [0:0] o_w2);
  logic [3:0] r0;
  logic [3:0] r1;
  wire [3:0] p0 = ((b | a) | (r0 ^ r0));
  wire [3:0] n0; wire [3:0] v0; s u0(clk, r0, (r1 == a ? r1 : a), n0, v0);
  wire [3:0] n1; wire [3:0] v1; s u1(clk, r0, (r1 & r1), n1, v1);
  wire  w2 = (~(r1 & p0));
  logic [3:0] n2 = 4'd3;
  always_ff @(posedge clk) r0 <= b;
  always_ff @(posedge clk) r1 <= a ^ r1;
  always @(negedge w2) n2 <= n2 + 1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_w2 = w2;
endmodule
