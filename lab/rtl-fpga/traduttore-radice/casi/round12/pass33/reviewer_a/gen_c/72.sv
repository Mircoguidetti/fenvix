module s(input clk, input logic [0:0] x = 1'd1, y, output logic [3:0] n, output [0:0] v); wire z = ^x; wire [0:0] g = x ^ y; assign v = g; always @(posedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_r1, output [0:0] o_r2, output [0:0] o_p0, output [3:0] o_n0, output [0:0] o_v0, output [3:0] o_n1, output [0:0] o_v1);
  logic [0:0] r0;
  logic [0:0] r1;
  logic [0:0] r2 = 1'd0;
  wire [0:0] p0 = (r1 + b);
  wire [3:0] n0; wire [0:0] v0; s u0(clk, (~r1), a, n0, v0);
  wire [3:0] n1; wire [0:0] v1; s u1(clk, 1'd0, r0, n1, v1);
  always_ff @(negedge clk) r2 <= a ^ r2;
  always_ff @(posedge clk) r0 <= a ^ r0;
  always_ff @(negedge clk) r1 <= a ^ r1;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_r2 = r2;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
