//T d_zero2
module d_zero2(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
wire [7:0] n = a & 8'h0; assign y = n/n; assign z = (b*n)/(n*b);
endmodule
