module t(input clk, input [3:0] lo, hi, input [16:1] d, output y); assign y = d[(lo + hi) >> 1]; endmodule
