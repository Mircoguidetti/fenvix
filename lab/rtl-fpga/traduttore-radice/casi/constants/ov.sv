module c1 #(parameter P = 3, Q = 2, parameter [3:0] R = 1, S = 2, parameter int T = 4, localparam Z = 5)(input [7:0] d, output [63:0] y); assign y = {P, Q[0], R, S, T} + d + (P > 2 ? 1 : 0); endmodule
module c2 (d, y); parameter A = 3; parameter signed [3:0] B = 1; parameter C = 2, D = 9; input [7:0] d; output [63:0] y; assign y = {A, B, C} + d + D; endmodule
module ov(input clk, input [7:0] d, output reg [63:0] q0, q1, q2, q3, q4);
  wire [63:0] a, b, c, e, f;
  c1 #(.P('1), .Q('0), .R('1), .S('1), .T('1)) u0(d, a);
  c1 #('1, 1, '1, '0) u1(d, b);
  c2 #('1, '1, ('1)) u2(d, c);
  c2 #(.D('1), .B('1)) u3 (d, e);
  c2 #(.A('1)) u4 [0:0] (d, f);
  always @(posedge clk) begin q0 <= a; q1 <= b; q2 <= c; q3 <= e; q4 <= f; end
endmodule
