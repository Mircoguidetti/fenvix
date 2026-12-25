module t_or3(input clk, input [2:0] p, q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p << 3) | q | r] <= d; assign o = m[q]; endmodule
