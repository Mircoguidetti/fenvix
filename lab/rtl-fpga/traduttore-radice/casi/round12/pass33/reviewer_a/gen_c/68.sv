module s(input clk, input logic [69:0] x = 70'd34, y, output logic [3:0] n, output [69:0] v); wire z = x < y; wire [69:0] g = x ^ y; assign v = g; always @(negedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_r1, output [69:0] o_p0, output [69:0] o_p1, output [3:0] o_n0, output [69:0] o_v0, output [3:0] o_n1, output [69:0] o_v1, output [3:0] o_n2, output [69:0] o_v2);
  logic [69:0] r0;
  logic [69:0] r1;
  wire [69:0] p0 = (r0 + (r0 & b));
  wire [69:0] p1 = ((p0 & r1) ^ (r0 & a));
  wire [3:0] n0; wire [69:0] v0; s u0(clk, (p0 ^ p1), 70'd25, n0, v0);
  wire [3:0] n1; wire [69:0] v1; s u1(clk, 70'd52, 70'd31, n1, v1);
  wire [3:0] n2; wire [69:0] v2; s u2(clk, r1, (r1 | b), n2, v2);
  always_ff @(posedge clk) r1 <= r1 + 1;
  always_ff @(negedge clk) r0 <= a;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
