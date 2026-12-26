module gh9 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
for (genvar i = 0; 16'(i) < U + 16'(S >>> 2); i++) assign o[i] = 1; assign e1 = o != 16'hffff;
endmodule
