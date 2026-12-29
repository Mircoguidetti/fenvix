module t(input clk, input [3:0] a, output [3:0] y, output z); assign #1 y = ~a; buf (z, a[0]); endmodule
