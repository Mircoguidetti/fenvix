module s(input clk, input logic [7:0] x = 8'd42, y, output logic [3:0] n, output [7:0] v); wire z = x < y; wire [7:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [7:0] a, b, output [7:0] o_r0, output [7:0] o_r1, output [7:0] o_p0, output [7:0] o_p1, output [3:0] o_n0, output [7:0] o_v0, output [3:0] o_n1, output [7:0] o_v1);
  logic [7:0] r0;
  logic [7:0] r1 = 8'd20;
  wire [7:0] p0 = (r0 & b);
  wire [7:0] p1 = ((a >> 1) & (r1 == a ? r1 : a));
  wire [3:0] n0; wire [7:0] v0; s u0(clk, r0, (r1 & p0), n0, v0);
  wire [3:0] n1; wire [7:0] v1; s u1(clk, 8'd8, p0, n1, v1);
  always_ff @(posedge clk) r0 <= a ^ r0;
  always_ff @(posedge clk) r1 <= r1 + 1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
