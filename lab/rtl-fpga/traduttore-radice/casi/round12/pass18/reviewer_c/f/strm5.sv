module t(input clk, input [7:0] a, output logic [3:0] x, output logic [3:0] y [2]); assign x = {<<{a}}; endmodule
