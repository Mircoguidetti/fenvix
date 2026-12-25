module m14(input clk, input c, input [7:0] a, b, output logic [7:0] y); assign y = (a ^ b ^ b) / a; endmodule
