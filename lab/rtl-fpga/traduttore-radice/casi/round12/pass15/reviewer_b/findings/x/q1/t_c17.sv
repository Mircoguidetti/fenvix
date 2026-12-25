module t_c17(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] q [3]; always_ff @(posedge clk) q <= {a, q[0:1]}; assign y = q[2]; endmodule
