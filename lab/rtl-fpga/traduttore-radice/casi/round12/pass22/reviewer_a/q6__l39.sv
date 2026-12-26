// l39
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = s[0] ? a : s[1] ? b : 3;
 assign h = s[0] ? a : (s[1] ? b : 8'd3);
endmodule
