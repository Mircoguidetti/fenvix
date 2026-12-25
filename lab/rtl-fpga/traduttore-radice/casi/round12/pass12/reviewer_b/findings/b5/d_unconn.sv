//T d_unconn
module d_unconn(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub u(.a(a),.b(),.y(y),.n()); assign z=0; endmodule module sub(input [7:0] a, input [7:0] b=8'h3, output [7:0] y, n); assign y=a+b; assign n=a;
endmodule
