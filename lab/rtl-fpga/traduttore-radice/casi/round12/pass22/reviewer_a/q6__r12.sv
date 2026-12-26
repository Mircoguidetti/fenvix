// r12
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam int Y = 5.5 > 5 ? 2 : 1;
 assign g = Y + a;
 assign h = a + 2;
endmodule
