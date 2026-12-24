//C clk=2
module sat33(input clk, input [31:0] a, b, output logic [32:0] y); assign y = {32{a > b}} + 33'(a); endmodule
