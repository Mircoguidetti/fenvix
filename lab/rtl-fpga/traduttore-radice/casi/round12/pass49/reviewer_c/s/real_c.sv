//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
localparam real R = 1.5; assign z = int'(R * 4); assign y = 0;
endmodule
