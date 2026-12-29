module s(input clk, input logic [69:0] x, y, output logic [3:0] n, output [69:0] v); wire z = ^x; wire [69:0] g = x ^ y; assign v = g; always @(x) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_p0, output [3:0] o_n0, output [69:0] o_v0, output [3:0] o_n1, output [69:0] o_v1, output [3:0] o_n2, output [69:0] o_v2);
  logic [69:0] r0 = 70'd2;
  wire [69:0] p0 = (b + (b | r0));
  wire [3:0] n0; wire [69:0] v0; s u0(clk, b, a, n0, v0);
  wire [3:0] n1; wire [69:0] v1; s u1(clk, (r0 | a), (a + b), n1, v1);
  wire [3:0] n2; wire [69:0] v2; s u2(clk, r0, b, n2, v2);
  always_ff @(negedge clk) r0 <= r0 + 1;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
