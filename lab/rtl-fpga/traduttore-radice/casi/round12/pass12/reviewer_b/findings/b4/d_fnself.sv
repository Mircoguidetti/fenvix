//T d_fnself
module d_fnself(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
function automatic [7:0] f(input [7:0] p); f = p / p; endfunction assign y = f(a); assign z = f(8'd3);
endmodule
