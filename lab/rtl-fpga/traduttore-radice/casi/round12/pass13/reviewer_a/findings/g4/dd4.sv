module dd4(input clk, input [2:0] a, b, output logic [3:0] v, output logic [3:0] w); 
 reg [3:0] k = 3; localparam [3:0] C = 4; always @* v = f(a); always @* w = f(a) + b[0];
 function [3:0] f(input [2:0] x); f = x + b + C + k; endfunction
 always @(posedge clk) k <= k + 1;
endmodule
