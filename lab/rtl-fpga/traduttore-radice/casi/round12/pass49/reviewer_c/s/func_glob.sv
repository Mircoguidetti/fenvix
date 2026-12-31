//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic [7:0] f(input [7:0] x); return x ^ b; endfunction assign y = f(a); assign z = 0;
endmodule
