package p; function automatic logic [7:0] rev(input logic [7:0] x); for (int i = 0; i < 8; i++) rev[i] = x[7-i]; endfunction endpackage
module n1(input clk, input [7:0] d, output logic [7:0] y); assign y = p::rev(d); endmodule
