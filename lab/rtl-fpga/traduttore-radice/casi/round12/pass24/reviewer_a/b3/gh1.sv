module gh1 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam K = (U + 16'(S >>> 2) > 16'd17) ? 5 : 6; assign e1 = K != 6; assign o = K;
endmodule
