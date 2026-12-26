module d2(input clk, input [3:0] a, input [1:0] i, output [3:0] y); logic [3:0] m[4] = '{4'd1,4'd2,4'd3,4'd4}; assign m[0] = a; assign y = m[i]; endmodule
