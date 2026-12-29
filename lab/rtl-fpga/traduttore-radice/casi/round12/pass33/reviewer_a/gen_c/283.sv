module s(input clk, input logic [69:0] x = 70'd36, y, output logic [3:0] n, output [69:0] v); wire z = x != 0; wire [69:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_p0, output [69:0] o_p1, output [3:0] o_n0, output [69:0] o_v0, output [3:0] o_n1, output [69:0] o_v1);
  logic [69:0] r0 = 70'd33;
  wire [69:0] p0 = ((a ^ r0) ^ (r0 + a));
  wire [69:0] p1 = ((p0 >> 1) == (p0 | b) ? (p0 >> 1) : (p0 | b));
  wire [3:0] n0; wire [69:0] v0; s u0(clk, (~a), p1, n0, v0);
  wire [3:0] n1; wire [69:0] v1; s u1(clk, b, 70'd24, n1, v1);
  always_ff @(posedge clk) r0 <= r0 + 1;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
