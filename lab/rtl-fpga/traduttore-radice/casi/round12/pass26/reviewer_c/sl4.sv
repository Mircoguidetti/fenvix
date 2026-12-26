module sl4(input clk, input [19:0] a, output logic [19:0] z); assign z = {<<36{a}}; endmodule
