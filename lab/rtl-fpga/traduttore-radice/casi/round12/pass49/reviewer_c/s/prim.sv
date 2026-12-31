//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
and (y[0], a[0], b[0]); nor (y[1], a[1], b[1], e); xor #1 x1(y[2], a[2], b[2]); bufif1 (y[3], a[3], 1'b1); assign y[7:4] = 0; assign z = 0;
endmodule
