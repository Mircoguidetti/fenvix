// cs25
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = $signed({1'b0, a}) * sb;
 assign h = 16'({8'b0, a} * {{8{b[7]}}, b});
endmodule
