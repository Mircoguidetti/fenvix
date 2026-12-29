module m(input real r, output [7:0] y); assign y=int'(r); endmodule
module t(input clk, input [7:0] a, output [7:0] y); real r; assign r=a*1.5; m u(r,y); endmodule
