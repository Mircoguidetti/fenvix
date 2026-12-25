module t_c3(input clk, we, input [3:0] a, b, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:15]; always @(posedge clk) if (we) m[a] = d; always @(posedge clk) q <= m[b]; endmodule
