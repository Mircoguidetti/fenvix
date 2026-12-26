// ca1
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic signed [3:0] x; assign x = a[3:0]; logic signed [7:0] y; always_comb begin y = sb; y += x; end
 assign g = {8'b0, y};
 assign h = {8'b0, 8'(b + {{4{a[3]}}, a[3:0]})};
endmodule
