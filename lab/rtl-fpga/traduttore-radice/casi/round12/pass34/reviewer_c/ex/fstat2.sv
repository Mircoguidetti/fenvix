module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
function [7:0] f(input [3:0] z); reg [7:0] c; begin c = c + z; f = c; end endfunction reg [7:0] p; always @(posedge clk) q <= f(a); always @(negedge clk) p <= f(b); assign w=p;
endmodule
