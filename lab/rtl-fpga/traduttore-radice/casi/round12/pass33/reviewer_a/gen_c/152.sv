module s(input clk, input logic [7:0] x = 8'd6, y, output logic [3:0] n, output [7:0] v); wire z = ^x; wire [7:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [7:0] a, b, output [7:0] o_r0, output [7:0] o_r1, output [7:0] o_r2, output [7:0] o_p0, output [7:0] o_p1, output [3:0] o_n0, output [7:0] o_v0);
  logic [7:0] r0 = 8'd25;
  logic [7:0] r1;
  logic [7:0] r2 = 8'd62;
  wire [7:0] p0 = ((b & b) | (r0 + r2));
  wire [7:0] p1 = (r2 >> 1);
  wire [3:0] n0; wire [7:0] v0; s u0(clk, b, r0, n0, v0);
  always_ff @(negedge clk) r1 <= a;
  always_ff @(posedge clk) r0 <= a;
  always_ff @(negedge clk) r2 <= b;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
