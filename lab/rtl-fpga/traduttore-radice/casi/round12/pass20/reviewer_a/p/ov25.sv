
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = (8'd200 + a) / 2; assign e = (32'd200 + a) / 2;
endmodule
