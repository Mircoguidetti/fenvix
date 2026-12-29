module t(input [3:0] a, b, output [3:0] y, output [7:0] z); assign y = a[0] ? $left(z)+$low(a)+$size(z) : $increment(a)+$high(b); assign z = $bits(a)*{4'd0,b}; endmodule
