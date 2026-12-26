// r10
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam int Y = 1e9 / 434.7;
 assign g = 8'(Y) + a;
 assign h = 8'(32'd2300437) + a;
endmodule
