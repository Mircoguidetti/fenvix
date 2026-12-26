module gh6 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
function automatic int f(input logic [15:0] x); return x + 1; endfunction localparam int K = f(U + 16'(S >>> 2)); assign e1 = K != 17; assign o = K;
endmodule
