// r8
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 localparam Y = 50_000_000 / 115200;
 assign g = 8'(Y) + a;
 assign h = a + 8'd178;
endmodule
