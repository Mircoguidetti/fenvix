
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = (1'b1 << a[2:0]) == 1'b1; assign e = a[2:0] == 0;
endmodule
