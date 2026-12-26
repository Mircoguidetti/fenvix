// sh4
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a >> sb;
 assign h = b > 7 ? 8'b0 : a >> b[2:0];
endmodule
