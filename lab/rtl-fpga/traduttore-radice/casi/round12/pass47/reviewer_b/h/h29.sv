module h29(input logic clk, input logic [3:0][7:0] a, output logic [7:0] y); assign y = a.xor(); endmodule
