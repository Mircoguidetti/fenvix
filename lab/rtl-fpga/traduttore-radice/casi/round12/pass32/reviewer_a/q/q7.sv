// q7 function guarded outside, wrong number
module t(input clk, input [6:0] i, input [99:0] f, output q); function automatic g(input [6:0] k, input [99:0] v); g = v[k]; endfunction assign q = i < 110 ? g(i, f) : 1'b0; endmodule
