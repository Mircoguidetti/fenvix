//C clk=2
module maskvar(input clk, input [2:0] op, input a, input [63:0] d, output logic [63:0] y); assign y = d & {32{a}}; endmodule
