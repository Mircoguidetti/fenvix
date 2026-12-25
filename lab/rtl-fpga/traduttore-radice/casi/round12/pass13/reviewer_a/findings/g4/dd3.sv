module dd3(input clk, input [2:0] a, output logic [3:0] v, output [3:0] y); 
 always @* v = a; assign y = f(a);
 function [3:0] f(input [2:0] x); reg [3:0] t; begin t = 0; if (x[0]) t = x + v; f = t; end endfunction
endmodule
