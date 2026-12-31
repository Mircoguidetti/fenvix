//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
localparam logic [7:0] R [8] = '{1, 2, 3, 5, 8, 13, 21, 34}; assign y = R[s]; assign z = 0;
endmodule
