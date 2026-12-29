module s(input clk, input logic [32:0] x, y, output logic [3:0] n, output [32:0] v); wire z = x != 0; wire [32:0] g = x ^ y; assign v = g; always @(x) n = n + 1; endmodule
module t(input clk, input [32:0] a, b, output [32:0] o_r0, output [32:0] o_r1, output [32:0] o_p0, output [3:0] o_n0, output [32:0] o_v0, output [3:0] o_n1, output [32:0] o_v1);
  logic [32:0] r0;
  logic [32:0] r1 = 33'd35;
  wire [32:0] p0 = ((r1 | r1) + (r0 ^ r1));
  wire [3:0] n0; wire [32:0] v0; s u0(clk, 33'd18, 33'd6, n0, v0);
  wire [3:0] n1; wire [32:0] v1; s u1(clk, (~a), r0, n1, v1);
  always_ff @(posedge clk) r0 <= a ^ r0;
  always_ff @(posedge clk) r1 <= a;
  assign o_r0 = r0;
  assign o_r1 = r1;
  assign o_p0 = p0;
  assign o_n0 = n0;
  assign o_v0 = v0;
  assign o_n1 = n1;
  assign o_v1 = v1;
endmodule
