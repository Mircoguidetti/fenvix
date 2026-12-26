// l24
module t(input clk, input [7:0] a, b, input [31:0] s, output [0:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a + 1'b1 == 1'b0;
 assign h = a == 255;
endmodule
