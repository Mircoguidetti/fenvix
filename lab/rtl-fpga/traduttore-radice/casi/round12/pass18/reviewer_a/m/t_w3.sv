module t_w3(input clk, input [7:0] a, output [15:0] y, z); wire [4:0] n = 20; wire [15:0] k = 16'hffff; assign y = k << n; assign z = {8'd0, a} >> n; endmodule
