
module tern_z (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
wire [15:0] b1; assign b1 = v ? d : 'z; assign b1 = !v ? e : 'z; assign y = b1;
endmodule
