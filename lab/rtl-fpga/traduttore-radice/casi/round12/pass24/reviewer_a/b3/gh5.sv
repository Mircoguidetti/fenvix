module gh5 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic [15:0] K = $clog2(U + 16'(S >>> 2)); assign e1 = K != 4; assign o = K;
endmodule
