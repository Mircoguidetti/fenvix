
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x, y; alias x = {y[0], y[1], y[2], y[3], y[4], y[5], y[6], y[7]}; assign x = a; assign o = y; assign e = {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]};
endmodule
