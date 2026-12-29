module c1(input logic signed [11:0] a, input logic signed [3:0][7:0] b, input logic c, output logic [39:0] v); typedef logic [11:0] b_t; assign v = {b_t'(c ? a >> 4 : b)}; endmodule
module c2(input logic signed [11:0] a, input logic signed [31:0] b, input logic c, output logic [39:0] v); typedef logic [11:0] b_t; assign v = {b_t'(c ? a >> 4 : b)}; endmodule
module c3(input logic signed [11:0] a, input logic signed [3:0][7:0] b, input logic c, output logic [39:0] v); assign v = {12'(c ? a >> 4 : b)}; endmodule
module c4(input logic signed [11:0] a, input logic signed [3:0][7:0] b, input logic c, output logic [11:0] v); assign v = c ? a >> 4 : b; endmodule
module c5(input logic signed [11:0] a, input logic signed [31:0] b, input logic c, output logic [11:0] v); assign v = c ? a >> 4 : b; endmodule
module c6(input logic signed [11:0] a, input logic signed [3:0][7:0] b, output logic [39:0] v); typedef logic [11:0] b_t; assign v = {b_t'((a >> 4) + b)}; endmodule
module c7(input logic signed [11:0] a, input logic signed [3:0][7:0] b, output logic [35:0] v); assign v = (a >> 4) | b; endmodule
module c8(input logic signed [11:0] a, input logic signed [3:0][7:0] b, input logic c, output logic [35:0] v); assign v = c ? a : b; endmodule
