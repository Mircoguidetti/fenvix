module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = x != 0; wire [0:0] g = x ^ y; assign v = g; always @(posedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_r1, output [0:0] o_p0, output [0:0] o_p1, output [0:0] o_p2, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [0:0] o_w1, output [3:0] o_n2, output [0:0] o_v2);
  logic [0:0] r0 = 1'd1;
  logic [0:0] r1;
  wire [0:0] p0 = ((b >> 1) & (a ^ b));
  wire [0:0] p1 = ((r1 + r0) + (r1 ^ r1));
  wire [0:0] p2 = ((b | a) + p0);
  wire [0:0] w0 = (b >> 1);
  logic [3:0] n0;
  wire [0:0] w1 = (r0 & p0);
  logic [3:0] n1 = 4'd3;
  wire [3:0] n2; wire [0:0] v2; s u2(clk, (r1 == r0 ? r1 : r0), 1'd0, n2, v2);
  always_ff @(posedge clk) r0 <= b;
  always_ff @(posedge clk) r1 <= a ^ r1;
  always @(w0) n0 = n0 + a[0];
  always @(w1) n1 = n1 + a[0];
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_w1 = w1;
  assign o_n2 = n2;
  assign o_v2 = v2;
endmodule
