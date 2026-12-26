// sh2
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = sa >>> b[2:0];
 assign h = {{16{a[7]}}, a} >> b[2:0];
endmodule
