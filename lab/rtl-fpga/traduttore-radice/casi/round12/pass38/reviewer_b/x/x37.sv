
module x37(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
wire logic [7:0] n = ~a; tri [7:0] t; assign t = e ? a : 'z; assign t = !e ? b : 'z; assign q = t; assign r = n;
endmodule
