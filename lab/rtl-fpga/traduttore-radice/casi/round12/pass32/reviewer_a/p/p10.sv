// p10 guard in a ternary, function with its own index
module t(input clk, input [6:0] i, input [99:0] f, output q); function g(input [6:0] k); g = f[k]; endfunction assign q = i < 100 ? g(i + 7'd1) : 1'b0; endmodule
