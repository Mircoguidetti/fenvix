// ar2 signed concat part cond
module t(input signed [7:0] a, b, input c, output [15:0] g, h, g1, h1); assign g = c ? a : b[7:0]; assign h = c ? {8'b0, a} : {8'b0, b}; assign g1 = c ? a >>> 1 : -b; assign h1 = c ? {{9{a[7]}}, a[7:1]} : -{{8{b[7]}}, b}; endmodule
