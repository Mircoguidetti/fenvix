//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
wire [7:0] bb; assign bb = e ? a : 'z; assign bb = !e ? b : 'z; assign y = bb; assign z = 0;
endmodule
