//T d_modn
module d_modn(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
assign y=a%7; assign z=(a*257)/10; 
endmodule
