module q(input clk, input en, input [3:0] d, output reg [3:0] r, output [3:0] u2);
 reg [3:0] u, t; reg k; 
 function [3:0] f(input [3:0] x); f = x + 4'd1; endfunction
 always @(*) u = f(4'd3);
 always @* t = $clog2(9);
 always @* k = 1'b1 & 1'b1;
 assign u2 = u^t^{3'd0,k};
endmodule
