// r5
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam int Y = $ceil(10/4.0);
 assign g = Y + a;
 assign h = a + 3;
endmodule
