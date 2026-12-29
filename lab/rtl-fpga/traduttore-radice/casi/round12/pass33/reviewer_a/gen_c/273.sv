module s(input clk, input logic [2:0] x = 3'd4, y, output logic [3:0] n, output [2:0] v); wire z = x < y; wire [2:0] g = x ^ y; assign v = g; always @(posedge z) n = n + 1; endmodule
module t(input clk, input [2:0] a, b, output [2:0] o_r0, output [2:0] o_r1, output [2:0] o_r2, output [2:0] o_p0, output [2:0] o_p1, output [2:0] o_p2, output [3:0] o_n0, output [2:0] o_v0, output [3:0] o_n1, output [2:0] o_v1);
  logic [2:0] r0;
  logic [2:0] r1;
  logic [2:0] r2 = 3'd1;
  wire [2:0] p0 = ((a >> 1) == (r0 >> 1) ? (a >> 1) : (r0 >> 1));
  wire [2:0] p1 = ((b ^ r2) == (b | r2) ? (b ^ r2) : (b | r2));
  wire [2:0] p2 = ((b | r1) ^ (p0 | a));
  wire [3:0] n0; wire [2:0] v0; s u0(clk, r0, (r2 | a), n0, v0);
  wire [3:0] n1; wire [2:0] v1; s u1(clk, (~r0), 3'd3, n1, v1);
  always_ff @(negedge clk) r2 <= b;
  always_ff @(posedge clk) r0 <= a ^ r0;
  always_ff @(negedge clk) r1 <= a ^ r1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
