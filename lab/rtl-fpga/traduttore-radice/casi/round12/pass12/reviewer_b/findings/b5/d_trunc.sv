//T d_trunc
module d_trunc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
assign y=a*b+i; assign z=(a+b)>>1; 
endmodule
