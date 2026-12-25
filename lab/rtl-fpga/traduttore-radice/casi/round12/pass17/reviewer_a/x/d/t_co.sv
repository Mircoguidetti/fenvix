module t_co(input clk, input s, u, input [2:0] q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[s ? (u ? 8 : 16) : (u ? q : 3)] <= d; assign o = m[q]; endmodule
