// b5 vector driven only in part, rest own value
module s4(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); logic [7:0] w = 8'h33; s4 v(a[7:4], w[7:4]); initial r = w; assign y = w; endmodule
