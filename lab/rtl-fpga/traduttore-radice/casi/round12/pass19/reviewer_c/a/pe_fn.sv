module t(input [7:0] d, output [7:0] q);
wire [7:0] w = 8'hA5;
function [7:0] f(input [7:0] a, input [7:0] b); f = a + b; endfunction
assign q = f(w[11:4], d);
endmodule
