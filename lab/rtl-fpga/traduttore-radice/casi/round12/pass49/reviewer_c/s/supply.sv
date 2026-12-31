//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
supply0 g; supply1 v; assign y = {8{v}} & a | {8{g}}; assign z = 0;
endmodule
