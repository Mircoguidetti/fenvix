module t(input a, input [3:0] b, input [3:0] c, output reg [3:0] y); // written before, whole
reg [3:0] v; function [3:0] f(input x); f = {4{x}} ^ v ^ c; endfunction
always @* begin v=b; y=f(a); end endmodule
