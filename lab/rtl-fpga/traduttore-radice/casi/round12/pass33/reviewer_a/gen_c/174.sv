module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = ^x; wire [0:0] g = x ^ y; assign v = g; always @(negedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_r1, output [0:0] o_p0, output [0:0] o_p1, output [3:0] o_n0, output [0:0] o_w0, output [3:0] o_n1, output [0:0] o_v1, output [3:0] o_n2, output [0:0] o_w2);
  logic [0:0] r0;
  logic [0:0] r1 = 1'd0;
  wire [0:0] p0 = ((r0 == a ? r0 : a) + r0);
  wire [0:0] p1 = ((p0 + a) | r0);
  wire [0:0] w0 = (a ^ b);
  logic [3:0] n0 = 4'd3;
  wire [3:0] n1; wire [0:0] v1; s u1(clk, r0, (p1 >> 1), n1, v1);
  wire [0:0] w2 = ((p1 >> 1) + (a >> 1));
  logic [3:0] n2 = 4'd3;
  always @(w0) n0 <= n0 + 1;
  always @(w2) n2 = n2 + 1;
  always_ff @(posedge clk) r0 <= a ^ r0;
  always_ff @(posedge clk) r1 <= a ^ r1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_w0 = w0;
  assign o_n1 = n1;
  assign o_v1 = v1;
  assign o_n2 = n2;
  assign o_w2 = w2;
endmodule
