module t(input clk, input [7:0] a, output logic [7:0] y);
 wire [7:0] w; assign #1 w = a; assign y = w;
endmodule
