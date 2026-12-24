//C clk=2
module a2(input clk, input [32:0] a1, input a, output logic y1); assign y1 = {32{a}} > a1; endmodule
