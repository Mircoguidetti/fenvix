// q6 function automatic without a guard
module t(input clk, input [6:0] i, input [99:0] f, output q); function automatic g(input [6:0] k, input [99:0] v); g = v[k]; endfunction assign q = g(i + 7'd1, f); endmodule
