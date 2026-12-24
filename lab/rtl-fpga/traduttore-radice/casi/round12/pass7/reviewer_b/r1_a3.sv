//C clk=2
module a3(input clk, input [62:0] a0, input [32:0] a1, input [6:0] a3, output logic y1); assign y1 = {32{a0 <= a3}} > a1; endmodule
