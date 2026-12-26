
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a + s % 8'sd3; assign e = a + ({24'b0,s} % 3);
endmodule
