module t_an2(input clk, input [4:0] p, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[(p | 5'h8) & 5'hf] <= d; assign o = m[q]; endmodule
