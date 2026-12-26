
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a[3:0] ==? {2'b1x, b[1:0]}; assign e = a[3] && a[1:0] == b[1:0];
endmodule
