module t(input clk, input signed [11:0] i, input [15:0] d, input [1:0] a, output logic [15:0] o); logic [3:0][15:0] q; always_ff @(posedge clk) q[2'(i >>> 3)] <= d; assign o = q[a]; endmodule
