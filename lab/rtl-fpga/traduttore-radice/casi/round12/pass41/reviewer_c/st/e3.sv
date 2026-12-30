module e3(input clk, input [3:0][7:0] a, output logic [9:0] s, output logic [7:0] x); assign s = a.sum() with (10'(item)); assign x = a[0]; endmodule
