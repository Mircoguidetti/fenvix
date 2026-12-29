module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
function [3:0] f(input x); f = b + x; endfunction reg [3:0] z; always @* z = f(en); assign w=z;
endmodule
