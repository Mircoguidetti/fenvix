module rf_let(input clk, input [3:0] a, b, output [4:0] q, output r); let s(x, y) = x + y; let gt(x) = x > 3; assign q = s(a, b); assign r = gt(a - b); endmodule
