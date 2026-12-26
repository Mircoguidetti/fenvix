// ca2
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic signed [7:0] y; always_comb begin y = sb; y /= 8'd3; end
 assign g = y;
 assign h = b / 3;
endmodule
