module s(input clk, input logic [69:0] x = 70'd39, y, output logic [3:0] n, output [69:0] v); wire z = x != 0; wire [69:0] g = x ^ y; assign v = g; always @(x) n = n + y[0] + 4'd1; endmodule
module t(input clk, input [69:0] a, b, output [69:0] o_r0, output [69:0] o_p0, output [3:0] o_n0, output [69:0] o_v0);
  logic [69:0] r0 = 70'd35;
  wire [69:0] p0 = ((r0 & a) + (r0 + b));
  wire [3:0] n0; wire [69:0] v0; s u0(clk, b, 70'd5, n0, v0);
  always_ff @(posedge clk) r0 <= b;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
endmodule
