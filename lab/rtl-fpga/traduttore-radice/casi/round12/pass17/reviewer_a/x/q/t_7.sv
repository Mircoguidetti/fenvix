module t_7(input clk, input [7:0] a, input [3:0] w, input [1:0] r, output logic [7:0] o); logic [7:0] m [4:7]; always_ff @(posedge clk) m[w] <= a; assign o = m[{1'b1, r}]; endmodule
