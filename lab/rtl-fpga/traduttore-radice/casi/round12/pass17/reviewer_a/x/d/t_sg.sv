module t_sg(input clk, input signed [3:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (p != -1) m[p + 1] <= d; assign o = m[q]; endmodule
