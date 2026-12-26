//C clk=2
module pw1(input clk, input [7:0] b, input signed [63:0] c, input [63:0] d, output logic [63:0] y); assign y = 1 && (2 ** c); endmodule
