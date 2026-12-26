// l26
module t(input clk, input [7:0] a, b, input [31:0] s, output [0:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = (a + b) == 300;
 assign h = 9'(a) + 9'(b) == 300;
endmodule
