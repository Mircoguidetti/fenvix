module t_s15(input clk, input [3:0] a, output [7:0] o); //CLK clk=2
wire [3:0] n; child c(.a(a), .o(n), .p(o[3:0])); assign o[7:4] = n; endmodule
module child(a, o, p, z); input a, z; output [3:0] o, p; wire a; assign o = {4{a}}; assign p = {3'b0, undeclared}; assign undeclared = z; endmodule
