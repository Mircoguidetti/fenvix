module t_3(input clk, input [7:0] a, input [1:0] w, input [1:0] r, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) m[w] <= a; assign o = m[r + 3'd1]; endmodule
