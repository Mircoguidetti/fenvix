module t(input clk, input [3:0] n, input [15:0] d, output [1:0] y); logic [1:16] v; assign v=d; assign y=v[n+:2]; endmodule
