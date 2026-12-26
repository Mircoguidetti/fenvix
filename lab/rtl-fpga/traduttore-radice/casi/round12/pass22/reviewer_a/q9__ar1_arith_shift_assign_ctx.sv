// ar1 arith shift assign ctx
module t(input signed [7:0] a, output [15:0] g, h, g1, h1); assign g = (a >>> 1) + 8'sd1; assign h = 16'({{9{a[7]}}, a[7:1]} + 16'd1); assign g1 = {a >>> 1}; assign h1 = {8'b0, a[7], a[7:1]}; endmodule
