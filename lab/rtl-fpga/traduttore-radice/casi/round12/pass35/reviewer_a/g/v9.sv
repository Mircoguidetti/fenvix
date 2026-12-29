module t(input [31:0] v, input signed [3:0] n, output [3:0] y); localparam B=-2; assign y=v[n+B+:4]; endmodule
