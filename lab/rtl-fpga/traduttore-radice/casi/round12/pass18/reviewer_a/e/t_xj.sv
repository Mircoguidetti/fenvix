module t_xj(input clk, input [7:0] a, output [7:0] y, z);
  assign y = a[7:4] + a[3:0] + 1'b1; assign z = (a[7:4] + a[3:0]) + 1'b1 > 4'd15 ? 8'd1 : 8'd0;
endmodule
