//T d_attr
module d_attr(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [3:0][7:0] t; assign t={a,b,a,b}; assign y=$left(t)+$right(t)+$size(t)+$bits(t)+$high(t,2)+$dimensions(t)+$increment(t); assign z=$clog2(9)+t[$high(t)];
endmodule
