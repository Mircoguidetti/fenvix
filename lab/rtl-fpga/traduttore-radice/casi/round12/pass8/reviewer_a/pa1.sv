module pa1(input clk, input [7:0] a, b, input [31:0] e, output logic [95:0] y); assign y = {5'(b), {32{a==b}}, e, 27'(a)} >> 19; endmodule
