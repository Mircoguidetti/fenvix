module t(input clk, input [7:0] a, output [7:0] z);
 wire [0:0] k; assign k = 1'h0; assign z = (1'b0 >= (32'h0 % k)) + a;
endmodule
