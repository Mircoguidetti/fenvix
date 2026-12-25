module t_an(input clk, input [4:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p & 5'h1f) & (p | 5'h18)] <= d; assign o = m[q]; endmodule
