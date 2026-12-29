module s(input clk, input logic [32:0] x = 33'd23, y, output logic [3:0] n, output [32:0] v); wire z = x == y; wire [32:0] g = x ^ y; assign v = g; always @(x) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [32:0] a, b, output [32:0] o_r0, output [32:0] o_p0, output [32:0] o_p1, output [32:0] o_p2, output [3:0] o_n0, output [32:0] o_v0, output [3:0] o_n1, output [32:0] o_w1);
  logic [32:0] r0 = 33'd2;
  wire [32:0] p0 = (a >> 1);
  wire [32:0] p1 = ((b ^ b) | p0);
  wire [32:0] p2 = (~(p1 | p0));
  wire [3:0] n0; wire [32:0] v0; s u0(clk, p2, a, n0, v0);
  wire [32:0] w1 = ((b >> 1) ^ (b >> 1));
  logic [3:0] n1 = 4'd3;
  always_ff @(negedge clk) r0 <= b;
  always @(w1) n1 = n1 + r0[0] + 2;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_w1 = w1;
endmodule
