module t(input [3:0] a, output [3:0] q);
function [3:0] f(input [3:0] x, input [3:0] y); f = (x == y) ? 4'd3 : 4'd1; endfunction
assign q = f(a, 4'b0x00);
endmodule
