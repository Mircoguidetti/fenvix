
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire x; pullup (x); assign x = c ? a[0] : 1'bz; assign o = x; assign e = c ? a[0] : 1;
endmodule
