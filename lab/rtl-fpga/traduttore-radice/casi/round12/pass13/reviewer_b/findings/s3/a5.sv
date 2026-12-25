module a5(input clk, input [7:0] a, input e, output logic [7:0] q, z);
 function [7:0] f(input [7:0] x); reg [7:0] t; begin case (x[1:0]) 0: begin t = x + 1; f = t; end 1: begin t = x - 1; f = t ^ 3; end default: f = x; endcase end endfunction
 always @(posedge clk) if (e) q <= f(a); assign z = f(q); endmodule
