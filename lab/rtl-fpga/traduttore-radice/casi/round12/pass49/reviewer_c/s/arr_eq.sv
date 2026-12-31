//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] u [2], v [2]; assign u = '{a, b}; assign v = '{b, a}; assign y = u == v; assign z = 0;
endmodule
