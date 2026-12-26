// r22
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam int Y = 3000000000.0;
 assign g = 8'(Y >> 24) + a;
 assign h = a + 8'(32'd3000000000 >> 24);
endmodule
