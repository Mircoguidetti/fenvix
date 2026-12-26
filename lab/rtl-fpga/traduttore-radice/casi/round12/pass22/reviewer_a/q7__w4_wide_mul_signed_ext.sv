// w4 wide mul signed ext
module t(input signed [39:0] a, b, output [99:0] g, h); assign g = a * b; assign h = {{60{a[39]}}, a} * {{60{b[39]}}, b}; endmodule
