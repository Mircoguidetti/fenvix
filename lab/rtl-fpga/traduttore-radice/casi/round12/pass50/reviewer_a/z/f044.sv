module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [0:7] r; assign r = a; assign y = r[2:5] + r[1+:3] + r[7-:2];
endmodule
