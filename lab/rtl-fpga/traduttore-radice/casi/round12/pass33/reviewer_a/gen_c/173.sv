module s(input clk, input logic [3:0] x = 4'd10, y, output logic [3:0] n, output [3:0] v); wire z = x != 0; wire [3:0] g = x ^ y; assign v = g; always @(x) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_r1, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_p2, output [3:0] o_n0, output [3:0] o_v0, output [3:0] o_n1, output [3:0] o_v1);
  logic [3:0] r0;
  logic [3:0] r1;
  wire [3:0] p0 = (a + r0);
  wire [3:0] p1 = (b & b);
  wire [3:0] p2 = ((b >> 1) | (~a));
  wire [3:0] n0; wire [3:0] v0; s u0(clk, r1, 4'd6, n0, v0);
  wire [3:0] n1; wire [3:0] v1; s u1(clk, p1, (r1 ^ p2), n1, v1);
  always_ff @(negedge clk) r0 <= a ^ r0;
  always_ff @(posedge clk) r1 <= r1 + 1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
