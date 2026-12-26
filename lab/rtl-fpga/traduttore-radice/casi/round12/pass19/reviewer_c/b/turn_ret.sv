module t(input [3:0] a, output [7:0] q);
function [7:0] f(input [3:0] x); return 8'({<<{x}}); endfunction
assign q = f(a);
endmodule
