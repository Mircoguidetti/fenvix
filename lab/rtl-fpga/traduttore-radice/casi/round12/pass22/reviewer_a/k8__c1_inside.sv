// c1 inside
module t(input signed [7:0] a, output g, h); assign g = type(a)'(a + 1) inside {[1:9], 20}; assign h = a >= 0 && a < 9 || a == 19; endmodule
