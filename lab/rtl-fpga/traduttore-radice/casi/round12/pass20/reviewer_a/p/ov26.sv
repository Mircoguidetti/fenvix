
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] t = (8'd200 + a) / 8'd2; assign o = t; wire [7:0] z = 8'd200 + a; assign e = z / 2;
endmodule
