module t_ta2(input clk, input [3:0] a, b, output [3:0] o); if (1) begin : g wire [3:0] w; assign w = a; assign w = b; assign o = w; end endmodule
