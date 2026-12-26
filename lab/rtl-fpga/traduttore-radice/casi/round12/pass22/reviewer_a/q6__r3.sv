// r3
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam X = 7/2.0; localparam int Y = X;
 assign g = Y + a;
 assign h = a + 4;
endmodule
