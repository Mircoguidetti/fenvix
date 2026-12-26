module t18(input clk, input [7:0] a, output logic [7:0] y); assign y = {<<3{a}}; endmodule
