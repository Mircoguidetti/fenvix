module m_cond_index(input clk, input s, input [2:0] a, b, input [7:0] d, output [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) m[s ? a : b] <= s ? d : ~d; assign q = m[s ? b : a]; endmodule
