//T d_neg
module d_neg(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
wire signed [7:0] t = a; assign y = (-t)/(-t); assign z = (t-a)/(t-a);
endmodule
