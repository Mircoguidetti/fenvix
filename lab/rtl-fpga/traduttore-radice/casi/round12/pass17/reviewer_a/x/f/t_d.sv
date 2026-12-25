module t_d(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(a & 6'h38) | (q & r) | r] <= d; assign o = m[q]; endmodule
