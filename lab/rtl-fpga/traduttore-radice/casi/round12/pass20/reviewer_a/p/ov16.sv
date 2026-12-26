
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [2:0] t = {a[0] + a[1] + a[2]}; assign o = t; assign e = ^a[2:0];
endmodule
