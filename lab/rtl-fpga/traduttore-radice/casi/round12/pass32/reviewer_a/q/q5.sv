// q5 function automatic
module t(input clk, input [6:0] i, input [99:0] f, output q); function automatic g(input [6:0] k, input [99:0] v); g = v[k]; endfunction assign q = i < 100 ? g(i + 7'd1, f) : 1'b0; endmodule
