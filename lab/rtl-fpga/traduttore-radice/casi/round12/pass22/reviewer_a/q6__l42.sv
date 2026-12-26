// l42
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = 2 ** a[2:0] ** 1;
 assign h = 1 << a[2:0];
endmodule
