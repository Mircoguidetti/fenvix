// ca4
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic [7:0] y; always_comb begin y = b; y /= sa; end
 assign g = y;
 assign h = a == 0 ? 8'd0 : b / a;
endmodule
