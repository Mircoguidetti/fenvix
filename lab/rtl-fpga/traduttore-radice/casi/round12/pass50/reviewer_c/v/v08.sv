module v08 (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y); wire [15:0] w = 0; assign w = d & e; assign y = w; endmodule
