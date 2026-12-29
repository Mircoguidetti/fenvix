module s(input clk, input logic [3:0] x = 4'd4, y, output logic [3:0] n, output [3:0] v); wire z = x < y; wire [3:0] g = x ^ y; assign v = g; always @(posedge z) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_n0, output [3:0] o_v0, output [3:0] o_n1, output [3:0] o_v1);
  logic [3:0] r0;
  wire [3:0] p0 = ((b ^ a) == (a ^ b) ? (b ^ a) : (a ^ b));
  wire [3:0] p1 = (~(p0 + a));
  wire [3:0] n0; wire [3:0] v0; s u0(clk, (a >> 1), 4'd13, n0, v0);
  wire [3:0] n1; wire [3:0] v1; s u1(clk, (~b), (b ^ a), n1, v1);
  always_ff @(negedge clk) r0 <= r0 + 1;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
