
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] t = 1'b1 << a[2:0]; assign o = t; assign e = 8'd1 << a[2:0];
endmodule
