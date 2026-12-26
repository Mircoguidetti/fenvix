package p; function logic [2:0] pri(input logic [7:0] x); pri = 0; for (int i = 7; i >= 0; i--) if (x[i]) pri = i[2:0]; endfunction endpackage
module n5(input clk, input [7:0] d, output logic [2:0] y); assign y = p::pri(d); endmodule
