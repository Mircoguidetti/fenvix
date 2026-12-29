module s(input clk, input logic [3:0] x = 4'd6, y, output logic [3:0] n, output [3:0] v); wire z = ^x; wire [3:0] g = x ^ y; assign v = g; always @(x) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_p0, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [3:0] o_v1, output [3:0] o_n2, output [3:0] o_v2);
  logic [3:0] r0 = 4'd10;
  wire [3:0] p0 = (b == (b == a ? b : a) ? b : (b == a ? b : a));
  wire  w0 = ^((p0 | p0) == b ? (p0 | p0) : b);
  logic [3:0] n0;
  wire [3:0] n1; wire [3:0] v1; s u1(clk, b, (a & p0), n1, v1);
  wire [3:0] n2; wire [3:0] v2; s u2(clk, 4'd0, 4'd14, n2, v2);
  always_ff @(posedge clk) r0 <= a ^ r0;
  always @(posedge w0) n0 = n0 + r0[0] + 2;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
