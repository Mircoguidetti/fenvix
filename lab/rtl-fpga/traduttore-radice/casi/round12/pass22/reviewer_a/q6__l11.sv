// l11
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = 8'b1010_1010 ^ a;
 assign h = a ^ 8'haa;
endmodule
