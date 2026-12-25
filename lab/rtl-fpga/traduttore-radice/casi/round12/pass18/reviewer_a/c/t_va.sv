module t_va(input clk, input [3:0] a, b, output y, z, w, k);
  assign y = a + b > 15; assign z = a + b > 4'd15; assign w = (a + b) >> 1 > 7; assign k = {a + b} > 15;
endmodule
