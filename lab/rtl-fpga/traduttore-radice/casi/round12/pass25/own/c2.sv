module t(input [3:0] a, b, output [7:0] y, z); assign y = 8'(a + b); assign z = {4'd0, a + b}; endmodule
