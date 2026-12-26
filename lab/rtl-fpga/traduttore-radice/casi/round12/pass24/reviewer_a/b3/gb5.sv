module gb5 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic [15:0] A [2] = '{U + 16'(S >>> 2), U - 16'(S >>> 1)}; assign e1 = A[0] != 16 || A[1] != 28; assign o = A[0];
endmodule
