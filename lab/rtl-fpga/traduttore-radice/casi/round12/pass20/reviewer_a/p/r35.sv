
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a ==? 8'b1x0z_1111; assign e = a[7] & ~a[5] & a[3:0] == 15;
endmodule
