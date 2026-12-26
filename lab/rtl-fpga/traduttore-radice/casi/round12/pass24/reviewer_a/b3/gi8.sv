module gi8 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
assign o = {U + 16'(S >>> 2)}; assign e1 = o != 16;
endmodule
