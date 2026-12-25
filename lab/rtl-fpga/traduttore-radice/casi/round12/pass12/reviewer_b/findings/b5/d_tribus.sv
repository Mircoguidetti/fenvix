//T d_tribus
module d_tribus(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire [7:0] bus; assign bus = s ? a : 'z; assign bus = !s ? b : 'z; assign y = bus; assign z = {bus,a};
endmodule
