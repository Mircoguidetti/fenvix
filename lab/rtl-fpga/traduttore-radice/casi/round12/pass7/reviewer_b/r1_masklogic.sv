//C clk=2
module masklogic(input clk, input [2:0] op, input a, b, input [63:0] d, output logic [63:0] y); assign y = d & {32{a && op == 1}}; endmodule
