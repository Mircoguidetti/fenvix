module t_sh6(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (p < 7) m[((p - 1) << 3) + q - p] <= d; assign o = m[q]; endmodule
