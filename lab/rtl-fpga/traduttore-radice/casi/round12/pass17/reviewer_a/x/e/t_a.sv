module t_a(input clk, input [2:0] p, input [1:0] q, input [7:0] d, input [2:0] r, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(p << 2) + q] <= d; assign o = m[r]; endmodule
