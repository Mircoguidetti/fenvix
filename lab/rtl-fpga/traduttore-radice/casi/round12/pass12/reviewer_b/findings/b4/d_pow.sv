//T d_pow
module d_pow(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = (a**1)/a; assign z = (a<<1)/(a*2);
endmodule
