module q1(input logic signed [15:0] a, v, input logic c, output logic [15:0] y); assign y = 8'(c ? a >> 4 : v); endmodule
module q2(input logic signed [1:0][7:0] a, input logic signed [15:0] v, input logic c, output logic [15:0] y); assign y = 8'(c ? v : a >> 4); endmodule
module q3(input logic signed [1:0][7:0] a, input logic signed [7:0] v, input logic c, output logic [15:0] y); assign y = 8'((c ? v : a) >> 4); endmodule
module q4(input logic signed [1:0][7:0] a, input logic signed [15:0] v, input logic c, output logic [15:0] y); assign y = 8'(v | (a >> 4)); endmodule
module q5(input logic signed [7:0] v, input logic signed [1:0][7:0] a, input logic c, output logic [15:0] y, z); assign y = 8'(c ? v >> 4 : a[0]); assign z = 8'(c ? v >> 4 : a); endmodule
module q6(input logic signed [7:0] v, input logic signed [1:0][7:0] a, input logic c, output logic [15:0] y, z); assign y = 8'((v >> 4) + a); assign z = 8'((v >> 4) ^ a[1]); endmodule
module q7(input logic signed [3:0] v, input logic signed [1:0][7:0] a, input logic c, output logic [15:0] y, z); assign y = 8'(a + (v >> 1)); assign z = 8'(c ? (v >> 1) : 12'sd5); endmodule
module q8(input logic signed [3:0] v, input logic signed [1:0][7:0] a, input logic [1:0][7:0] b, output logic [15:0] y, z); assign y = 8'((v >> 1) & b); typedef struct packed {logic signed [1:0][7:0] f;} s; s x; assign x = a; assign z = 6'((v >> 1) | x.f); endmodule
