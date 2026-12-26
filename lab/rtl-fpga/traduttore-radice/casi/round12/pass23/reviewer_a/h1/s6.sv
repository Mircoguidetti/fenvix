//# s6
typedef logic [3:0] w_t;
module t (input clk, input [15:0] a, output [15:0] o); w_t y; assign y = a; 
typedef logic [7:0] w_t; w_t x; assign x = a; assign o = {x, y}; endmodule
