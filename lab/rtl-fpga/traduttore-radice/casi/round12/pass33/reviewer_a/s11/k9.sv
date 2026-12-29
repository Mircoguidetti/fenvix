module t(input clk, input signed a, b, output [3:0] y); assign y = {a < b, a > 0, a == -1, a >= b}; endmodule
