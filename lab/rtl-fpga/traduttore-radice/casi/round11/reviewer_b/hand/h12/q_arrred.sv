//C clk=2
module q_arrred(input [7:0] a [0:3], output [7:0] s, output [7:0] x, output [7:0] o); assign s = a.sum(); assign x = a.xor(); assign o = a.or() with (item & 8'h0f); endmodule
