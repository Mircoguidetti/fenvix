module t(input [31:0] v, input signed [3:0] n, output [3:0] y); int k; always_comb k=n; assign y=v[k+:4]; endmodule
