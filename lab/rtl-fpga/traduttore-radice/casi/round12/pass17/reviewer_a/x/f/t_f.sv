module t_f(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[((a >> 3) << 3) + q + r] <= d; assign o = m[q]; endmodule
