module sy(input [3:0] i, output [7:0] o); assign o = i + 1; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
function [3:0] f(input x); f = b + x; endfunction sy u(f(en), w);
endmodule
