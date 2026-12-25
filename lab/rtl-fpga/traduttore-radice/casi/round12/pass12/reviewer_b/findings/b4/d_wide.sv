//T d_wide
module d_wide(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [99:0] w; assign w = {92'b0,a}/{92'b0,a}; assign y = w[7:0]; wire [99:0] v = {a,b,84'b0}; assign z = 8'(v/v);
endmodule
