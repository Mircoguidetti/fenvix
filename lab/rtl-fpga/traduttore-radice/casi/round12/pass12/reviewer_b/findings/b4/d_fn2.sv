//T d_fn2
module d_fn2(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
function automatic [7:0] f(input [7:0] p, q); return p / q; endfunction assign y = f(a,a); assign z = f(a,b);
endmodule
