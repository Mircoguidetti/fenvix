module x7(input logic signed [3:0][7:0] v, input signed [7:0] a, input [1:0] i, output logic signed [15:0] c, d); assign c = v[i]; assign d = v[1] * a; endmodule
