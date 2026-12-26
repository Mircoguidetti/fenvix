module t(input [3:0] a, output [7:0] p, q);
function [7:0] f(input [7:0] x); f = x; endfunction
assign p = f({<<{a}}); assign q = {<<{a}};
endmodule
