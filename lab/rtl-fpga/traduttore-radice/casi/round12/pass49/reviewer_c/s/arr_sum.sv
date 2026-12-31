//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] x [4]; assign x = '{a, b, a, b}; always_comb begin y = x.sum(); z = x.xor(); end
endmodule
