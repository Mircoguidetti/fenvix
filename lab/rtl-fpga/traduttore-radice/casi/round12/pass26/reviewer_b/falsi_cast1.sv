module cast1(input clk, input [128:0] a, input [5:0] k, output [47:0] y); assign y = 48'(a[k +: 87]); endmodule
