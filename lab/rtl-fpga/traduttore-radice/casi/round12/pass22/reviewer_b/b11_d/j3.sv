module sub(input [7:0] a, output o); typedef logic [3:0] b_t; assign o=^a[2:0]; endmodule
module t(input clk, input signed [7:0] a, output [15:0] y, output z); typedef logic [5:0] b_t; assign y=a**b_t'(2); sub s(a,z); logic [3:0][7:0] v; assign v={4{a}}; wire [7:0] w=b_t'(v>>4); endmodule
