//C clk=2 
module l1(input clk,input [3:0] a,b,output reg [3:0] y); wire one=1'b1; function [3:0] f(input [3:0] x); f=a^x; endfunction always @(one) y=f(4'd3); endmodule
