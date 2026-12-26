module t20(input clk, input [7:0] a, output logic [7:0] y); assign y = {<<4{a[4:0], a[7:5]}}; endmodule
