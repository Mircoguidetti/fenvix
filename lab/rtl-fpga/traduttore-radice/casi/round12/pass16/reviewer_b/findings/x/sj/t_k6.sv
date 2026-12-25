module t_k6(input [15:0] a, output [15:0] y); wire [15:0] t; assign t = {{<<{a[7:0]}}, a[15:8]}; assign y = t; endmodule //S a=257 //O y //W 8001
