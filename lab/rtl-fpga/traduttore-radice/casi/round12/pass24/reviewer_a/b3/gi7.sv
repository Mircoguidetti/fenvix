module gi7 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
typedef logic [U + 16'(S >>> 2) : 0] t; t q; assign q = '1; assign o = $bits(t); assign e1 = o != 17;
endmodule
