module t(input clk, input [15:0] a, output logic [7:0] y);
 byte b[2]; assign b = '{a[7:0], a[15:8]}; assign y = b[0] ^ b[1];
endmodule
