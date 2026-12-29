module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = x != 0; wire [0:0] g = x ^ y; assign v = g; always @(posedge z) n = n + 1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_r1, output [0:0] o_r2, output [0:0] o_p0, output [0:0] o_p1, output [0:0] o_p2, output [3:0] o_n0, output [0:0] o_v0);
  logic [0:0] r0;
  logic [0:0] r1;
  logic [0:0] r2 = 1'd0;
  wire [0:0] p0 = ((r1 == r2 ? r1 : r2) & (~r0));
  wire [0:0] p1 = ((~p0) >> 1);
  wire [0:0] p2 = ((r1 & b) >> 1);
  wire [3:0] n0; wire [0:0] v0; s u0(clk, 1'd1, 1'd0, n0, v0);
  always_ff @(posedge clk) r2 <= a;
  always_ff @(posedge clk) r0 <= r0 + 1;
  always_ff @(negedge clk) r1 <= a ^ r1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
