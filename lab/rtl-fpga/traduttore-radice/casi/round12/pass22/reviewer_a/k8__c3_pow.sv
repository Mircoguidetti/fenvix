// c3 pow
module t(input signed [7:0] a, output logic [7:0] g, h); assign g = type(a)'(a) ** 2; assign h = a * a; endmodule
