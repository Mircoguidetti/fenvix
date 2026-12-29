module s(input clk, input logic [3:0] x = 4'd2, y, output logic [3:0] n, output [3:0] v); wire z = x != 0; wire [3:0] g = x ^ y; assign v = g; always @(negedge z) n = n + 1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_r1, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_n0, output [3:0] o_v0);
  logic [3:0] r0;
  logic [3:0] r1 = 4'd7;
  wire [3:0] p0 = ((r1 & b) == (~r0) ? (r1 & b) : (~r0));
  wire [3:0] p1 = (~(p0 + a));
  wire [3:0] n0; wire [3:0] v0; s u0(clk, (p1 | a), (r1 >> 1), n0, v0);
  always_ff @(posedge clk) r1 <= a ^ r1;
  always_ff @(posedge clk) r0 <= a ^ r0;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
