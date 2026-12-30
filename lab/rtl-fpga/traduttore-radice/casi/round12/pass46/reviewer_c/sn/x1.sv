module x1(input logic signed [3:0][7:0] v, input signed [7:0] a, input [1:0] i, output logic c); assign c = v[0] < a; endmodule
