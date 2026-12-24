//C clk=2
module a7(input clk, input [7:0] a0, input [63:0] a1, input [7:0] a3, output logic [63:0] y1); assign y1 = {32'd0, {32{a0 == a3}}} & a1; endmodule
