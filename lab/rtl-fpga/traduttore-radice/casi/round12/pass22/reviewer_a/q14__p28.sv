// p28
module t(input clk, input [7:0] a, b, input [31:0] s, output [0:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = -a > 8'd5;
 assign h = 8'(-a) > 5;
endmodule
