module gh7 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
wire [U + 16'(S >>> 2) : 16'd1] w = '1; assign e1 = $bits(w) != 16; assign o = $bits(w);
endmodule
