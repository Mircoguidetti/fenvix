// r16
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam int Y = $pow(2,3)+0.5 ;
 assign g = Y + a;
 assign h = a + 9;
endmodule
