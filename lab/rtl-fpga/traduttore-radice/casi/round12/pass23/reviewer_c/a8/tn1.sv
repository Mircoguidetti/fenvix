module xn1(input [15:0] d, output [15:0] o); assign o=d; endmodule
module tn1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; xn1 u(a[7:0]+b[7:0],o); assign y=o; assign e=16'(a[7:0])+16'(b[7:0]); endmodule 
