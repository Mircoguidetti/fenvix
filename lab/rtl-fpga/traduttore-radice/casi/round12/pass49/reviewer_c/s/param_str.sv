//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
localparam string M = "FAST"; if (M == "FAST") assign y = a; else assign y = b; assign z = 0;
endmodule
