module cast2(input clk, input [128:0] a, input [7:0] k, output [47:0] y); assign y = 48'(a[k % 40 +: 80]); endmodule
