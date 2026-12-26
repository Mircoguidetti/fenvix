// p14
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a - b - 3;
 assign h = 8'(a - (b + 3));
endmodule
