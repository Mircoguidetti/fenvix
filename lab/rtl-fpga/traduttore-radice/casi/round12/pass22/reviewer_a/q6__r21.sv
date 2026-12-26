// r21
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam longint Y = 64'(1.0e19 / 3);
 assign g = 8'(Y >> 40) + a;
 assign h = a + 8'(64'd3333333333333333333 >> 40);
endmodule
