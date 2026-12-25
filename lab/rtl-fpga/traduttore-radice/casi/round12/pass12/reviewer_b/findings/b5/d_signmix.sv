//T d_signmix
module d_signmix(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire signed [7:0] p=a, q=b; assign y=p>>>i; assign z=p*q+(p<q)-(-p)+(p>>>1)+$signed(a[3:0]);
endmodule
