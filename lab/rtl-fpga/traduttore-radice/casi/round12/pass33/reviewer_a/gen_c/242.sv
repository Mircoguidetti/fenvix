module s(input clk, input logic [3:0] x = 4'd4, y, output logic [3:0] n, output [3:0] v); wire z = ^x; wire [3:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [3:0] a, b, output [3:0] o_r0, output [3:0] o_p0, output [3:0] o_p1, output [3:0] o_p2, output [3:0] o_n0, output [3:0] o_w0);
  logic [3:0] r0;
  wire [3:0] p0 = (~(r0 + a));
  wire [3:0] p1 = ((p0 == a ? p0 : a) + (~p0));
  wire [3:0] p2 = ((a >> 1) == (p0 == p0 ? p0 : p0) ? (a >> 1) : (p0 == p0 ? p0 : p0));
  wire [3:0] w0 = ((~r0) ^ (~r0));
  logic [3:0] n0;
  always @(w0) n0 <= n0 + 1;
  always_ff @(negedge clk) r0 <= r0 + 1;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_p2 = p2;
  assign o_n0 = n0;
  assign o_w0 = w0;
endmodule
