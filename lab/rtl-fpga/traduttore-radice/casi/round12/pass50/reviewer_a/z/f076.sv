module t(input clk, input [7:0] a, output logic [7:0] y);
 wire [7:0] y1 = a, y2; assign y2 = y1; alias y3 = y2; wire [7:0] y3; assign y=y3;
endmodule
