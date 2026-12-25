//T d_genp
module d_genp(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] o[3]; sub #(0) s0(a,b,o[0]); sub #(1) s1(a,b,o[1]); sub #(2) s2(b,b,o[2]); assign y = o[0]^o[1], z=o[2]; endmodule module sub #(parameter M=0)(input [7:0] a,b, output [7:0] y); assign y = M ? a / (M==1 ? a : b) : a / b;
endmodule
