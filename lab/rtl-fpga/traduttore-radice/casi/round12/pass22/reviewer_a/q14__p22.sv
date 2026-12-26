// p22
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a ? 8'd1 : b ? 8'd2 : 8'd3;
 assign h = a != 0 ? 8'd1 : b != 0 ? 8'd2 : 8'd3;
endmodule
