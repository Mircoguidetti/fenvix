module s(input clk, input logic [3:0] x = 4'd4, y, output logic [3:0] n, output [3:0] v); wire z = ^x; wire [3:0] g = x ^ y; assign v = g; always @(negedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_n0, output [3:0] o_v0, output [3:0] o_n1, output [3:0] o_v1, output [3:0] o_n2, output [3:0] o_w2);
  logic [3:0] r0 = 4'd11;
  wire [3:0] p0 = b;
  wire [3:0] p1 = (r0 >> 1);
  wire [3:0] n0; wire [3:0] v0; s u0(clk, 4'd12, 4'd4, n0, v0);
  wire [3:0] n1; wire [3:0] v1; s u1(clk, b, (a + p1), n1, v1);
  wire [3:0] w2 = (~(r0 >> 1));
  logic [3:0] n2;
  always @(w2) n2 = n2 + a[0];
  always_ff @(negedge clk) r0 <= a;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_w2 = w2;
endmodule
