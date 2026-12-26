// l47
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = sa / -3;
 assign h = a[7] ? 8'(-a) / 3 : -(a / 3);
endmodule
