module t(input clk, input [7:0] a, b, input [2:0] i, output logic y, output [3:0] z); assign y = {a,b}[{1'b0,i}]; assign z = {a[3:0],b}[i+:4]; endmodule
