module sub(input [7:0] a, output o); typedef logic [3:0] b_t; assign o=a inside {b_t'(5),b_t'(a)}; endmodule
module t(input clk, input [7:0] a, output y, z); typedef logic [5:0] b_t; assign y=a inside {b_t'(5),b_t'(a)}; sub s(a,z); endmodule
