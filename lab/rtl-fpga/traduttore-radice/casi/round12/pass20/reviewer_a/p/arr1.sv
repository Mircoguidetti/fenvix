
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [0:3], y [3:0]; always_comb begin x[0] = a; x[1] = b; x[2] = s; x[3] = q; y = x; end assign o = {y[3], y[2], y[1], y[0]}; assign e = {a, b, s, q};
endmodule
