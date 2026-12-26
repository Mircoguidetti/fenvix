module gb4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
for (genvar i = 0; i < (U + 16'(S >>> 2)) - 10; i++) assign o[i] = 1; assign o[15:6] = 0; assign e1 = o != 16'h3f;
endmodule
