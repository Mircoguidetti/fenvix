module t(input [31:0] v, input signed [3:0] n, output [3:0] y); localparam signed [3:0] K=3; assign y=v[n-K+:4]; endmodule
