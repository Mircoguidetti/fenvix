module m15(input clk, input c, input [7:0] a, b, output logic [7:0] y); assign y = {a[7:4], a[3:0]} / a; endmodule
