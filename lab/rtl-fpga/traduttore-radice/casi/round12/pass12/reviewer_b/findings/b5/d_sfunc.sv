//T d_sfunc
module d_sfunc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
function [7:0] f(input [7:0] x); reg [7:0] t; begin t=x+1; f=t^b; end endfunction assign y=f(a); assign z=f(f(a));
endmodule
