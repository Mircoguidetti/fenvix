module s(input clk, input logic [32:0] x = 33'd9, y, output logic [3:0] n, output [32:0] v); wire z = x != 0; wire [32:0] g = x ^ y; assign v = g; always @(negedge z) n = n + 1; endmodule
module t(input clk, input [32:0] a, b, output [32:0] o_r0, output [32:0] o_r1, output [32:0] o_p0, output [3:0] o_n0, output [32:0] o_v0);
  logic [32:0] r0 = 33'd38;
  logic [32:0] r1;
  wire [32:0] p0 = (~(~a));
  wire [3:0] n0; wire [32:0] v0; s u0(clk, r0, (b >> 1), n0, v0);
  always_ff @(negedge clk) r0 <= b;
  always_ff @(posedge clk) r1 <= b;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
