module t(input [1:0] a, b, output [7:0] q);
function [7:0] f(input [1:0] x, y); f = 0; repeat (x + y) f = f + 1; endfunction
assign q = f(a, b);
endmodule
