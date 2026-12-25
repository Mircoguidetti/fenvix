module t_sh5(input clk, input [1:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p + 5) * 8 + q] <= d; assign o = m[q]; endmodule
