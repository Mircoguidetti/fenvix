// r4
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam real R = 100.0/3; localparam int Y = $rtoi(R*3);
 assign g = Y + a;
 assign h = a + 100;
endmodule
