module s(input clk, input logic [3:0] x = 4'd14, y, output logic [3:0] n, output [3:0] v); wire z = x != 0; wire [3:0] g = x ^ y; assign v = g; always @(negedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_r1, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [3:0] o_v1, output [3:0] o_n2, output [3:0] o_v2);
  logic [3:0] r0;
  logic [3:0] r1;
  wire [3:0] p0 = (~r1);
  wire [3:0] p1 = ((r0 == p0 ? r0 : p0) >> 1);
  wire  w0 = (p1 | (a | r0));
  logic [3:0] n0 = 4'd3;
  wire [3:0] n1; wire [3:0] v1; s u1(clk, p0, 4'd3, n1, v1);
  wire [3:0] n2; wire [3:0] v2; s u2(clk, (b == b ? b : b), 4'd13, n2, v2);
  always_ff @(posedge clk) r0 <= a;
  always @(negedge w0) n0 = n0 + r0[0] + 2;
  always_ff @(negedge clk) r1 <= b;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
