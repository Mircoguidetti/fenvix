
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire y = |(a & (a - 1)); assign o = y; assign e = $countones(a) > 1;
endmodule
