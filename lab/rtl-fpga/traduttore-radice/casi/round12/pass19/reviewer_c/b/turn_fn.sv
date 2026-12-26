module t(input [3:0] a, output [7:0] q);
function [7:0] f(input [7:0] x); f = x; endfunction
assign q = f(8'({<<{a}}));
endmodule
