module t_5(input clk, input [3:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) m[p << 1] <= d; assign o = m[r]; endmodule
