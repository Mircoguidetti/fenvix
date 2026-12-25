module t(input clk, input [63:0] a, b, input c, output o); assign o = 1'((65'(a) + 65'(b)) >> 64) ^ c; endmodule
