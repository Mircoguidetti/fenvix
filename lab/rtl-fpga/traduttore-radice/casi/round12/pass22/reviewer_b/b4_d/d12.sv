module t(input clk, input a,b, output y); tri0 w; assign w= b?a:1'bz; tri1 v; assign v= b?a:1'bz; assign y=w^v; endmodule
