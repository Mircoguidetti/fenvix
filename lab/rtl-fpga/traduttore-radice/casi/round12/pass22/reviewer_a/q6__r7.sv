// r7
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 parameter [7:0] Y = 1.5e1;
 assign g = Y + a;
 assign h = a + 15;
endmodule
