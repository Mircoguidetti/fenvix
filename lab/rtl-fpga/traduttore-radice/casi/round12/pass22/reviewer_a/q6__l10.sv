// l10
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = 4'shf + sa;
 assign h = {{8{a[7]}}, a} - 1;
endmodule
