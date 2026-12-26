module t(input [1:0] a, output [3:0] q);
function [3:0] f(input logic [0:3] x); f = x; endfunction
assign q = f('{a[0], a[1], 1'b0, 1'b1});
endmodule
