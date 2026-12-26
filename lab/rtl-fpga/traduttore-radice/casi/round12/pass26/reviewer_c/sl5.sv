module sl5(input clk, input [47:0] a, output logic [47:0] z); assign z = {<<72{a}}; endmodule
