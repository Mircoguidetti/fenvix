// l45
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = -4'd2 % 4'd3 + a;
 assign h = a + 8'd1;
endmodule
