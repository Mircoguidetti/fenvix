module t_5(input clk, input [5:0] p, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[6'(p * 6'd8) + q + r] <= d; assign o = m[q]; endmodule
