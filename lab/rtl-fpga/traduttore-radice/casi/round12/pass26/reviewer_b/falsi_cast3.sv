module cast3(input clk, input [99:0] a, output [7:0] y); assign y = 8'(a) % 43; endmodule
